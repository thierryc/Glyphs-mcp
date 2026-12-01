#!/usr/bin/env python3
"""Install selected lean components with durable, whole-installation rollback."""
import argparse
from datetime import datetime, timezone
import uuid
from contextlib import ExitStack, contextmanager
import fcntl
import importlib.util
import json
import os
import platform
import re
import plistlib
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

# The desktop preflight runs with Python's isolated mode, which omits the
# script directory. Load only the helper modules shipped beside this script.
sys.path.insert(0, str(Path(__file__).resolve().parent))

from build_simple_v2 import _identity
from installation_transaction import InstallationTransaction, clean_finished_transactions, write_json

LABEL = 'com.ap.cx.glyphs-mcp-sidecar'
COMPONENTS = ('mcp', 'curve-inspector', 'reference-inspector')


@contextmanager
def installation_lock(root, *, create=False):
    with (root/'.install.lock').open('a' if create else 'rb') as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError as error:
            raise RuntimeError('Another installation is already running') from error
        yield


def cleanup_backups(home, *, apply=False):
    root = Path(home).expanduser().resolve()/'Library/Application Support/Glyphs MCP/lean-v2'
    with installation_lock(root):
        return clean_finished_transactions(root, apply=apply)


def restart_agent(agent, uid):
    domain = 'gui/' + str(uid)
    subprocess.run(['launchctl','bootout',domain+'/'+LABEL],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    for attempt in range(40):
        result = subprocess.run(['launchctl','bootstrap',domain,str(agent)],capture_output=True,text=True)
        if result.returncode == 0:
            if not plistlib.loads(Path(agent).read_bytes()).get('RunAtLoad', False):
                subprocess.run(['launchctl','kickstart',domain+'/'+LABEL],check=True,capture_output=True)
            return
        if result.returncode != 5 or attempt == 39:
            raise RuntimeError(result.stderr.strip() or 'The sidecar could not start')
        time.sleep(.25)


def installed_components(root, plugins):
    receipt = root/'installation.json'
    if receipt.exists():
        data = json.loads(receipt.read_text())
        if 'components' in data: return set(data['components'])
    names = {'mcp': 'Glyphs MCP Bridge.glyphsPlugin', 'curve-inspector': 'Glyphs Curve Inspector.glyphsReporter',
             'reference-inspector': 'Glyphs Reference Inspector.glyphsReporter'}
    return {key for key, name in names.items() if (plugins/name).exists()}


def service_controller(build, home):
    specification = importlib.util.spec_from_file_location('glyphs_install_control', build/'sidecar/glyphs_mcp_sidecar/control.py')
    module = importlib.util.module_from_spec(specification)
    # Read the verified source directly: importing must not create bytecode in
    # the immutable payload, even when a command-line caller omitted python -B.
    exec(compile(Path(specification.origin).read_bytes(), specification.origin, 'exec'), module.__dict__)
    return module.ServerControl(home)


def python_runtime_helper(build):
    helper = Path(build)/'sidecar/glyphs_mcp_protocol/python_runtime.py'
    specification = importlib.util.spec_from_file_location('glyphs_install_python', helper)
    module = importlib.util.module_from_spec(specification)
    exec(compile(helper.read_bytes(), str(helper), 'exec'), module.__dict__)
    return module


def is_running_glyphs4(metadata):
    identifier = metadata.get('CFBundleIdentifier')
    return identifier in {'com.GeorgSeifert.Glyphs4', 'com.GeorgSeifert.Glyphs4Beta'} or (
        identifier == 'com.GeorgSeifert.GlyphsBeta' and str(metadata.get('CFBundleShortVersionString', '')).startswith('4')
    )


def require_closed_font_processes(application):
    executable = Path(application).resolve() / 'Contents/MacOS'
    for pattern in ('^'+re.escape(str(executable))+'/', 'glyphs_mcp_sidecar.native_worker'):
        result = subprocess.run(['/usr/bin/pgrep', '-f', pattern], capture_output=True)
        if result.returncode == 0:
            raise ValueError('Close Glyphs and wait for active font tasks to finish before installing.')
        if result.returncode != 1:
            raise RuntimeError('Could not check active font processes. No service was stopped.')

    # All Glyphs 4 copies share this account's managed plug-in directory.
    result = subprocess.run(['/bin/ps', '-axo', 'comm='], capture_output=True, text=True, timeout=5)
    if result.returncode:
        raise RuntimeError('Could not check other Glyphs copies. No service was stopped.')
    for line in result.stdout.splitlines():
        match = re.fullmatch(r'(.+\.app)/Contents/MacOS/[^/]+', line.strip())
        if not match:
            continue
        try:
            info = plistlib.loads((Path(match[1])/'Contents/Info.plist').read_bytes())
        except (OSError, ValueError, plistlib.InvalidFileException):
            if Path(line.strip()).name.lower().startswith('glyphs'):
                raise RuntimeError('Could not verify a running Glyphs copy. No service was stopped.')
            continue
        if is_running_glyphs4(info):
            raise ValueError('Close all copies of Glyphs 4 before changing shared components.')


def stop_for_install(controller, application):
    """Recover a missing local secret without bypassing a rejected idle check."""
    try:
        return controller._run('stop')
    except FileNotFoundError as error:
        settings = controller._plist()
        configured = settings.get('EnvironmentVariables', {}).get('GLYPHS_MCP_BRIDGE_TOKEN_FILE')
        token = Path(configured).expanduser() if configured else controller.support/'bridge-token'
        if error.filename != str(token) or token.exists():
            raise
        # The caller owns .control.lock, blocking new v2 mutation dispatch.
        # Recheck live processes and persisted work before unloading a service
        # whose in-memory authentication secret can no longer be read.
        require_closed_font_processes(application)
        args = settings.get('ProgramArguments', [])
        jobs = Path(args[args.index('--jobs')+1]).expanduser() if '--jobs' in args else controller.support/'lean-v2/jobs'
        terminal = {'accepted', 'discarded', 'completed', 'cancelled', 'interrupted'}
        try:
            # Unlike glob, scandir does not silently suppress access errors.
            with os.scandir(jobs) as entries:
                paths = [Path(entry.path)/'state.json' for entry in entries if entry.name.startswith('job_')]
        except FileNotFoundError:
            if jobs.is_symlink():
                raise RuntimeError('Stored font tasks could not be verified. No service was stopped.') from error
            paths = []
        for path in paths:
            try:
                job = json.loads(path.read_text())
                if not isinstance(job, dict):
                    raise ValueError('Invalid job record')
            except (OSError, ValueError) as record_error:
                raise RuntimeError('Stored font tasks could not be verified. No service was stopped.') from record_error
            unresolved = (job.get('resultKind') in {'script', 'historical_restore'}
                          and job.get('status') in {'cancelled', 'interrupted'})
            if job.get('status') not in terminal or unresolved:
                raise RuntimeError('The bridge token is missing and unfinished font tasks were found. '
                                   'Resolve those tasks before retrying installation. No service was stopped.') from error
        state = controller.status()
        if state['loaded']:
            result = controller._launchctl('bootout', controller.domain+'/'+LABEL)
            if result.returncode:
                raise RuntimeError(result.stderr.strip() or 'The stale MCP service could not stop.') from error
        for _ in range(50):
            if not controller.status()['loaded']:
                print('Recovered missing bridge token: unloaded the stale MCP service; continuing installation.', file=sys.stderr)
                return
            time.sleep(.1)
        raise RuntimeError('The stale MCP service did not stop. Check the server logs.') from error


def install(build, home, python, application, companions=(), *, mcp=True, remove_components=(),
            only_components=(), start=False, reviewed_components=None):
    build, home = Path(build).resolve(), Path(home).expanduser().resolve()
    application = Path(application).resolve()
    app_info = plistlib.loads((application/'Contents/Info.plist').read_bytes())
    if not python_runtime_helper(build).is_glyphs4_application(app_info):
        raise ValueError('Select a Glyphs 4 application for the lean components')
    manifest = json.loads((build/'manifest.json').read_text())
    available = {item['id']: item for item in manifest['companions']}
    expected = {'mcp': 'Glyphs MCP Bridge.glyphsPlugin', 'curve-inspector': 'Glyphs Curve Inspector.glyphsReporter',
                'reference-inspector': 'Glyphs Reference Inspector.glyphsReporter'}
    if set(available) != set(expected)-{'mcp'} or len(manifest['companions']) != 2 or manifest['bridge']['bundle'] != expected['mcp']:
        raise ValueError('Invalid component manifest')
    if any(item['bundle'] != expected[name] for name,item in available.items()):
        raise ValueError('Invalid companion bundle path')
    for architecture, item in manifest.get('runtimes', {}).items():
        if architecture not in ('arm64','x86_64') or item['path'] != 'runtimes/'+architecture or item['python'] != 'bin/python3' or item['glyphsCLI'] != 'bin/glyphs':
            raise ValueError('Invalid private runtime path')
    requested = set(companions) | ({'mcp'} if mcp else set())
    removed = set(remove_components)
    only = set(only_components)
    if (requested | removed | only) - set(COMPONENTS) or requested & removed:
        raise ValueError('Unknown or conflicting component selection')
    if reviewed_components is not None and (not only or requested != only
                                            or set(reviewed_components) != only or removed):
        raise ValueError('Reviewed components must match the requested replacements')
    support = home/'Library/Application Support'
    root, plugins = support/'Glyphs MCP/lean-v2', support/'Glyphs 4/Plugins'
    # Verify every shipped component before touching the installation.
    checks = [(build/'sidecar', manifest['sidecar']['identity']),
              (build/manifest['bridge']['bundle'], manifest['bridge']['identity'])]
    checks += [(build/item['bundle'], item['identity']) for item in available.values()]
    checks += [(build/item['path'], item['identity']) for item in manifest.get('runtimes', {}).values()]
    for source, identity in checks:
        if _identity(source) != identity: raise ValueError('Build identity mismatch: '+source.name)
    if reviewed_components is not None:
        for path in (root, root.parent, plugins, plugins.parent):
            if path.is_symlink():
                raise ValueError('A linked installation needs review in Setup.')
    root.mkdir(parents=True, exist_ok=True)
    with installation_lock(root, create=True), ExitStack() as controls:
        allowed = {root/'sidecar', root/'runtime', root/'installation.json',
                   home/'Library/LaunchAgents'/(LABEL+'.plist'),
                   *(plugins/name for name in expected.values()),
                   plugins/'Glyphs MCP Bridge.glyphsPalette', plugins/'Glyphs MCP.glyphsPlugin'}
        controller = service_controller(build, home)
        controls.enter_context(controller.exclusive())
        pending = [json.loads(path.read_text()) for path in root.glob('transaction-*/journal.json')]
        interrupted = [item for item in pending if item['state'] not in ('committed', 'restored')
                       and any(entry['started'] for entry in item['entries'])]
        # Recover files only after a fresh idle check of a surviving process.
        if interrupted and controller.agent.exists() and controller.status()['loaded']:
            stop_for_install(controller, application)
        # Recover the receipt before deriving upgrade choices from it.
        recovered = InstallationTransaction.recover(root, allowed)
        previous_agent = home/'Library/LaunchAgents'/(LABEL+'.plist')
        if previous_agent.is_file() and any(
            item.get('launchAgentWasRunning', True)
            and (item.get('serviceWasStopped')
                 or item.get('launchAgentWasLoaded') and any(entry['started'] for entry in item['entries']))
            for item in recovered
        ):
            restart_agent(previous_agent, os.getuid())
        existing = installed_components(root, plugins)
        selected = (existing | requested) - removed
        # --only scopes the transaction. A scoped removal deliberately names
        # an item that will not remain selected, so only surviving items are
        # replacement sources while the removed item is still journaled.
        replaced = only - removed if only else set(selected)
        if not only <= selected | removed or not replaced <= selected:
            raise ValueError('A replacement-only component must be selected or removed')
        needs_runtime = bool(selected & {'mcp', 'reference-inspector'})
        runtime = manifest.get('runtimes', {}).get(platform.machine()) if needs_runtime else None
        if needs_runtime and manifest.get('runtimes') and runtime is None:
            raise ValueError('This installer has no runtime for this Mac architecture')
        python = (root/'runtime'/runtime['python'] if runtime else Path(python).absolute() if python else None) if needs_runtime else None
        if needs_runtime and (python is None or not runtime and not python.is_file()):
            raise ValueError('The bundled Python runtime is missing')
        bundles = {'mcp': manifest['bridge'], **available}
        sources = []
        if reviewed_components is not None:
            require_closed_font_processes(application)
            current = verify_reviewed_components(root, plugins, expected, existing, reviewed_components,
                                                runtime, bundles, manifest['sidecar']['identity'])
            replaced -= current
            if not replaced:
                return json.loads((root/'installation.json').read_text())
        if needs_runtime and runtime and replaced & {'mcp', 'reference-inspector'}:
            runtime_path = root/'runtime'
            if reviewed_components is None or not runtime_path.is_dir() or _identity(runtime_path) != runtime['identity']:
                sources.append((build/runtime['path'], runtime_path, runtime['identity']))
        if 'mcp' in replaced:
            sources.append((build/'sidecar', root/'sidecar', manifest['sidecar']['identity']))
        sources.extend((build/bundles[name]['bundle'], plugins/bundles[name]['bundle'], bundles[name]['identity'])
                       for name in COMPONENTS if name in replaced)
        result = _replace(build, home, root, plugins, application, manifest, selected, removed, replaced,
                          sources, python, runtime, start, controller, reviewed=reviewed_components is not None)
        controls.close()  # Only the installer lock is needed to prune old backups.
        try:
            clean_finished_transactions(root, apply=True)
        except (OSError, ValueError) as error:
            print(f'Could not clean up older installation backups: {error}', file=sys.stderr)
        return result


def verify_reviewed_components(root, plugins, names, existing, reviewed, runtime, bundles, bundled_sidecar):
    receipt_path = root/'installation.json'
    for target in (root, root.parent, plugins, plugins.parent, receipt_path):
        if target.is_symlink():
            raise ValueError('A linked installation needs review in Setup.')
    receipt = json.loads(receipt_path.read_text()) if receipt_path.is_file() else {}
    owned = {item['path']: item['identity'] for item in receipt.get('installed', [])}

    def matches(path, expected):
        return (bool(expected) and owned.get(str(path)) == expected and path.is_dir()
                and not path.is_symlink() and not any(item.is_symlink() for item in path.rglob('*'))
                and _identity(path) == expected)

    def verify(path, expected):
        if not matches(path, expected):
            raise ValueError(f'{path.name} no longer matches the reviewed installation. Open Setup to review it.')

    dependents = {'mcp', 'reference-inspector'}
    runtime_current = not runtime or not reviewed.keys() & dependents or matches(root/'runtime', runtime['identity'])
    current = set()
    for component, identity in reviewed.items():
        path = plugins/names[component]
        if (component in existing and matches(path, bundles[component]['identity'])
                and (component not in dependents or runtime_current)
                and (component != 'mcp' or matches(root/'sidecar', bundled_sidecar))):
            current.add(component)
            continue
        if identity == 'absent':
            if component in existing or path.exists() or path.is_symlink():
                raise ValueError(f'{path.name} appeared since review. Open Setup to check it.')
        else:
            if component not in existing:
                raise ValueError(f'{path.name} is no longer installed. Open Setup to check it.')
            verify(path, identity)
        if component == 'mcp':
            sidecar = root/'sidecar'
            if identity != 'absent':
                verify(sidecar, (receipt.get('sidecar') or {}).get('identity'))
            elif sidecar.exists() or sidecar.is_symlink():
                raise ValueError('An existing MCP server needs review in Setup.')

    if runtime and reviewed.keys() & dependents:
        path = root/'runtime'
        identity = (receipt.get('runtime') or {}).get('identity')
        if (not runtime_current or identity != runtime['identity']) and (path.exists() or path.is_symlink() or existing & dependents):
            verify(path, identity)
        if identity != runtime['identity']:
            installed_companions = {item['id']: item for item in receipt.get('companions', [])}
            for dependent in (existing & dependents) - reviewed.keys():
                installed = installed_companions.get(dependent)
                if dependent == 'mcp' or not installed or installed['version'] != bundles[dependent]['version']:
                    raise ValueError('The shared runtime is used by another installed component. Review its update in Setup.')
                verify(plugins/names[dependent], installed.get('identity'))
    return current


def _replace(build, home, root, plugins, application, manifest, selected, removed, replaced,
                sources, python, runtime, start, controller, *, reviewed=False):
    agent = home/'Library/LaunchAgents'/(LABEL+'.plist')
    receipt_path = root/'installation.json'
    if reviewed and (agent.is_symlink() or agent.parent.is_symlink()):
        raise ValueError('A linked MCP launch agent needs review in Setup.')
    removals = [plugins/name for name in ('Glyphs MCP Bridge.glyphsPalette', 'Glyphs MCP.glyphsPlugin')
                if not reviewed and ('mcp' in selected or 'mcp' in removed)
                and ((plugins/name).exists() or (plugins/name).is_symlink())]
    # Only replace the known MCP plugin, never a different same-named bundle.
    for target in removals:
        info = target/'Contents/Info.plist'
        if target.name == 'Glyphs MCP.glyphsPlugin':
            if not info.is_file() or plistlib.loads(info.read_bytes()).get('CFBundleIdentifier') != 'com.Thierry Charbonnel.MCPBridgePlugin':
                raise ValueError('An unrecognized plugin occupies '+str(target))
    bundles = {'mcp': manifest['bridge'], **{item['id']: item for item in manifest['companions']}}
    removals.extend(plugins/bundles[name]['bundle'] for name in removed)
    if 'mcp' in removed: removals.extend([root/'sidecar', agent])
    if not selected & {'mcp','reference-inspector'} and removed: removals.append(root/'runtime')
    old_agent = agent.read_bytes() if agent.exists() else None
    settings = plistlib.loads(old_agent) if old_agent else {}
    previous = json.loads(receipt_path.read_text()) if receipt_path.exists() else {}
    args = settings.get('ProgramArguments', [])
    port = args[args.index('--port')+1] if '--port' in args else str(previous.get('port', 9680))
    automatic = bool(settings.get('RunAtLoad', previous.get('autoStart', True)))
    logs = home/'Library/Logs/Glyphs MCP'
    cli = str(root/'runtime'/runtime['glyphsCLI']) if runtime else None
    with tempfile.TemporaryDirectory(prefix='.prepare-', dir=root) as tmp:
        temporary = Path(tmp)
        changes = [(source, target) for source, target, _ in sources]
        changes.extend((None, target) for target in removals)
        if 'mcp' in selected and (not reviewed or 'mcp' in replaced):
            logs.mkdir(parents=True, exist_ok=True)
            settings.update(Label=LABEL, ProgramArguments=[str(python), str(root/'sidecar/run.py'),
                '--transport','http','--port',str(port),'--glyphs-app',str(application)],
                RunAtLoad=automatic, KeepAlive=automatic, ThrottleInterval=10,
                StandardOutPath=str(logs/'sidecar.log'), StandardErrorPath=str(logs/'sidecar-error.log'))
            settings['AssociatedBundleIdentifiers'] = ['cx.ap.glyphsMcp']
            settings['EnvironmentVariables'] = {**settings.get('EnvironmentVariables', {}),
                'PYTHONDONTWRITEBYTECODE':'1','PYTHONNOUSERSITE':'1'}
            if cli: settings['EnvironmentVariables']['GLYPHS_MCP_GLYPHS_CLI'] = cli
            staged_agent = temporary/agent.name
            staged_agent.write_bytes(plistlib.dumps(settings,sort_keys=True))
            changes.append((staged_agent, agent))
        replaced_targets = {str(target) for _, target, _ in sources}
        removed_names = {bundles[name]['bundle'] for name in removed}
        removed_targets = {str(target) for target in removals}
        prior_installed = [item for item in previous.get('installed', [])
                           if item.get('path') not in replaced_targets
                           and Path(item.get('path', '')).name not in removed_names
                           and item.get('path') not in removed_targets]
        result = {'schemaVersion':2,'version':manifest['projectVersion'],'installerBuild':manifest['installerBuild'],'bridgeVersion':manifest['version'],
            'build':str(build),'components':sorted(selected),'application':str(application),
            'installed':prior_installed + [{'path':str(target),'identity':identity} for _,target,identity in sources],
            'launchAgent':str(agent) if 'mcp' in selected else None,'python':str(python) if python else None,
            'glyphsCLI':cli,'restartGlyphsRequired':True,'port':int(port),'autoStart':automatic}
        prior_details = previous.get('componentDetails', {})
        result['componentDetails'] = {name: (
            {**manifest.get('components', {}).get(name, {}), 'version': manifest.get('projectVersion', '2.0.0'),
             'identity': bundles[name]['identity']} if name in replaced or name not in prior_details
            else prior_details[name]) for name in selected if not reviewed or name in replaced or name in prior_details}
        runtime_changed = str(root/'runtime') in replaced_targets if reviewed else bool(replaced & {'mcp','reference-inspector'})
        if reviewed:
            if 'mcp' in selected and 'mcp' not in replaced:
                for key in ('bridgeVersion', 'application'):
                    if key in previous:
                        result[key] = previous[key]
            if not runtime_changed and old_agent and 'mcp' not in replaced:
                for key in ('python', 'glyphsCLI'):
                    if key in previous:
                        result[key] = previous[key]
        result['runtime'] = ({**runtime, 'architecture':platform.machine(), 'installedPath':str(root/'runtime')}
            if runtime and selected & {'mcp','reference-inspector'} and runtime_changed
            else previous.get('runtime') if selected & {'mcp','reference-inspector'} else None)
        result['bridge'] = ({**manifest['bridge'], 'version':manifest['version']} if 'mcp' in replaced
            else previous.get('bridge')) if 'mcp' in selected else None
        result['sidecar'] = ({**manifest['sidecar'], 'requires':['runtime']} if 'mcp' in replaced
            else previous.get('sidecar')) if 'mcp' in selected else None
        previous_companions = {item.get('id'): item for item in previous.get('companions', [])}
        result['companions'] = [(item if item['id'] in replaced or item['id'] not in previous_companions
                                 else previous_companions[item['id']])
                                for item in manifest['companions'] if item['id'] in selected
                                and (not reviewed or item['id'] in replaced or item['id'] in previous_companions)]
        staged_receipt = temporary/'installation.json'
        staged_receipt.write_text(json.dumps(result,indent=2)+'\n')
        changes.append((staged_receipt, receipt_path))
        transaction = InstallationTransaction(root, changes)
        result['backup'] = str(transaction.backup)
        # The receipt points to the exact recovery material for this installation.
        Path(transaction.data['entries'][-1]['stage']).write_text(json.dumps(result,indent=2)+'\n')
        # Startup is a post-install choice. Every replacement first stops an
        # existing service through the shared idle guard, including removals.
        service = controller.status() if agent.exists() else {}
        agent_was_loaded = service.get('loaded', False)
        restore_running_agent = agent_was_loaded
        if reviewed:
            restore_running_agent = agent_was_loaded and service.get('processRunning', False)
            transaction.data['launchAgentWasRunning'] = restore_running_agent
        transaction.data['launchAgentWasLoaded'] = agent_was_loaded
        write_json(transaction.journal, transaction.data)
        if agent_was_loaded:
            try:
                stop_for_install(controller, application)
            except BaseException:
                transaction.rollback()
                shutil.rmtree(transaction.stage)
                raise
            transaction.data['serviceWasStopped'] = True
            write_json(transaction.journal, transaction.data)
        def verify():
            for _, target, identity in sources:
                if _identity(target) != identity: raise RuntimeError('Installed identity mismatch: '+str(target))
            if runtime and selected & {'mcp','reference-inspector'}:
                subprocess.run([str(python), '-I', '-B', '-c', 'import fastmcp, glyphs_cli'], check=True,capture_output=True,timeout=30)
            if start and 'mcp' in selected and (restore_running_agent or old_agent is None):
                restart_agent(agent, os.getuid())
        try:
            def stop_replacement():
                if agent.exists() and controller.status()['loaded']:
                    stop_for_install(controller, application)
            if reviewed:
                try:
                    require_closed_font_processes(application)
                except BaseException:
                    transaction.rollback()
                    shutil.rmtree(transaction.stage)
                    raise
            transaction.apply(verify, before_rollback=stop_replacement)
        except BaseException:
            if transaction.data['state'] == 'restored' and restore_running_agent and old_agent and agent.exists():
                restart_agent(agent, os.getuid())
            raise
    return result


class SetupDiagnostics:
    """Bounded, correlated setup evidence; never inspect unrelated preferences or env."""
    def __init__(self, identity=None):
        self.identity = identity or str(uuid.uuid4())
        self.started = time.monotonic()

    def emit(self, event, **values):
        def clean(value):
            if isinstance(value, dict): return {key: clean(item) for key, item in value.items()}
            if isinstance(value, (tuple, list)): return [clean(item) for item in value]
            if not isinstance(value, str): return value
            value = value.replace(str(Path.home()), "~")
            value = re.sub(r"/Users/[^/\s\"']+", "~", value)
            for pattern in (
                r"(?i)(authorization\s*[:=]\s*)(?:bearer\s+)?[^\s\"']+",
                r"(?i)((?:api[_-]?key|token|secret|password|credential|license)\s*[:=]\s*)[^\s,;\"']+",
                r'(?i)("(?:api[_-]?key|token|secret|password|credential|license)"\s*:\s*")[^"]+',
            ):
                value = re.sub(pattern, r"\1[REDACTED]", value)
            return value[:8192]
        payload = {"schemaVersion": 1, "checkId": self.identity, "event": event,
                   "timestamp": datetime.now(timezone.utc).isoformat(),
                   "elapsedSeconds": round(time.monotonic()-self.started, 3), **values}
        print("GLYPHS_MCP_SETUP:" + json.dumps(clean(payload), ensure_ascii=False, sort_keys=True), file=sys.stderr, flush=True)


def preflight(build, application, diagnostics=None):
    diagnostics = diagnostics or SetupDiagnostics()
    diagnostics.emit("python.check-started", architecture=platform.machine(), macOS=platform.mac_ver()[0],
                     privatePythonVersion=sys.version.split()[0], privatePython=sys.executable,
                     application=str(application), payload=str(build))
    try:
        return _preflight(build, application, diagnostics)
    except Exception as error:
        message = str(error)
        reason = ("native-timeout" if isinstance(error, subprocess.TimeoutExpired) else
                  "framework-setting-missing" if "No Python framework path configured" in message else
                  "dependency-missing" if "No module named" in message else
                  "framework-load-failed" if "dlopen" in message or "loadFailed" in message else
                  "preference-read-failed" if "Could not read" in message else "check-failed")
        diagnostics.emit("python.check-failed", reason=reason, errorType=type(error).__name__, message=message)
        raise


def _preflight(build, application, diagnostics):
    manifest = json.loads((build/'manifest.json').read_text())
    runtime = manifest.get('runtimes', {}).get(platform.machine())
    if runtime is None: raise ValueError('The installer runtime is missing for this Mac')
    cli = build/runtime['path']/runtime['glyphsCLI']
    # Load the shipped, dependency-free resolver directly in isolated mode.
    python_runtime = python_runtime_helper(build)
    diagnostics.emit("python.launcher", path=str(cli), exists=cli.is_file(),
                     expectedPythonVersion=runtime.get("pythonVersion"), glyphsCLIVersion=runtime.get("glyphsCLIVersion"))
    python_args = python_runtime.python_arguments(application, diagnostic=lambda value:
        diagnostics.emit(value["event"], **{key: item for key, item in value.items() if key != "event"}))
    # The native worker uses the exact selected Glyphs application's scripting
    # environment. Private sidecar Python is intentionally a separate process.
    # The parent's -B flag does not reach this embedded Python interpreter.
    # Keep imports from creating __pycache__ inside the signed Glyphs app bundle.
    environment = dict(os.environ, PYTHONDONTWRITEBYTECODE='1', PYTHONNOUSERSITE='1')
    diagnostics.emit("python.native-started", timeoutSeconds=45, plugins="disabled",
                     explicitFramework=python_args[1] if python_args else None,
                     bytecodeDisabled=True, userSiteDisabled=True)
    probe = ('from GlyphsApp import GSFont; import sys,json,platform; '
             'print("GLYPHS_MCP_NATIVE_CONTEXT:"+json.dumps({"version":sys.version.split()[0],'
             '"prefix":sys.prefix,"executable":sys.executable,"architecture":platform.machine()})); '
             'print("GLYPHS_MCP_NATIVE_READY:" + sys.version.split()[0])')
    try:
        result = subprocess.run([str(cli),'run','--quiet','--app',str(application),'--plugins','',*python_args,
            '-c',probe],capture_output=True,text=True,timeout=45,env=environment)
    except subprocess.TimeoutExpired as error:
        diagnostics.emit("python.native-timeout", timeoutSeconds=45,
                         stdout=str(error.stdout or ""), stderr=str(error.stderr or ""))
        raise
    diagnostics.emit("python.native-result", exitCode=result.returncode,
                     stdout=result.stdout, stderr=result.stderr,
                     stdoutCharacters=len(result.stdout), stderrCharacters=len(result.stderr))
    ready_prefix = 'GLYPHS_MCP_NATIVE_READY:'
    output_lines = result.stdout.splitlines()
    version = next((line.removeprefix(ready_prefix).strip() for line in output_lines
                    if line.startswith(ready_prefix)), '')
    if result.returncode or not version:
        summary = (f'Glyphs Python check exited with status {result.returncode}.' if result.returncode
                   else 'Glyphs Python check did not report a Python version.')
        output = '\n'.join(line for line in output_lines
                           if not line.startswith(('GLYPHS_MCP_NATIVE_CONTEXT:', ready_prefix)))
        detail = result.stderr.strip() or output.strip()
        raise ValueError(f'{summary}\n{detail[-600:]}' if detail else summary)
    diagnostics.emit("python.check-passed", nativePythonVersion=version)
    return version


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--build',type=Path,default=Path(__file__).resolve().parents[1]/'build/simple-v2')
    parser.add_argument('--home',type=Path,default=Path.home())
    parser.add_argument('--python',type=Path)
    parser.add_argument('--glyphs-app',type=Path)
    parser.add_argument('--cleanup-backups', choices=('preview', 'apply'),
                        help='List or remove older completed installation backups without running setup.')
    parser.add_argument('--companion',action='append',default=[])
    parser.add_argument('--no-mcp',action='store_true')
    parser.add_argument('--remove',action='append',default=[],choices=COMPONENTS)
    parser.add_argument('--only',action='append',default=[],choices=COMPONENTS,
                        help='Replace only these selected components; preserve other installed bundles.')
    parser.add_argument('--expect-component', action='append', default=[], metavar='COMPONENT=IDENTITY',
                        help='Require the reviewed identity or an absent destination under the installation lock.')
    parser.add_argument('--start',action='store_true')
    parser.add_argument('--preflight-only',action='store_true')
    parser.add_argument('--skip-python-check',action='store_true',
                        help='Install without verifying Glyphs scripting Python; retain all installation checks.')
    parser.add_argument('--diagnostic-id', help='Correlate setup evidence with a desktop operation.')
    args=parser.parse_args()
    if args.cleanup_backups:
        try:
            result = cleanup_backups(args.home, apply=args.cleanup_backups == 'apply')
        except (OSError, RuntimeError, ValueError) as error:
            parser.exit(1, f'Could not clean up installation backups: {error}\n')
        print(json.dumps(result, indent=2))
        return
    if args.glyphs_app is None:
        parser.error('--glyphs-app is required for installation and preflight')
    reviewed = {}
    for entry in args.expect_component:
        component, _, identity = entry.partition('=')
        if (component not in COMPONENTS or component in reviewed
                or not re.fullmatch(r'absent|sha256:[a-f0-9]{64}', identity)):
            parser.error('Invalid reviewed component identity')
        reviewed[component] = identity
    diagnostics=SetupDiagnostics(args.diagnostic_id)
    diagnostics.emit('setup.requested', preflightOnly=args.preflight_only,
                     skipPythonCheckRequested=args.skip_python_check,
                     components=sorted((['mcp'] if not args.no_mcp else []) + args.companion),
                     remove=args.remove, only=args.only)
    if args.preflight_only or not args.skip_python_check and not (args.no_mcp and not args.companion and args.remove):
        python_version = preflight(args.build,args.glyphs_app,diagnostics)
    if args.preflight_only:
        print(json.dumps({'ok':True, 'pythonVersion':python_version})); return
    diagnostics.emit("installation.started", application=str(args.glyphs_app), payload=str(args.build))
    try:
        require_closed_font_processes(args.glyphs_app)
        if args.skip_python_check:
            diagnostics.emit('python.check-skipped', application=str(args.glyphs_app), reason='explicit-user-override')
            print('Glyphs Python check skipped at the user’s request. Scripting readiness remains unverified.',file=sys.stderr)
        result=install(args.build,args.home,args.python,args.glyphs_app,args.companion,
                       mcp=not args.no_mcp,remove_components=args.remove,
                       only_components=args.only,start=args.start,reviewed_components=reviewed or None)
        diagnostics.emit("installation.completed", components=result.get("components"), version=result.get("version"))
        print(json.dumps(result,sort_keys=True))
    except Exception as error:
        diagnostics.emit("installation.failed", errorType=type(error).__name__, message=str(error))
        raise



if __name__ == '__main__':
    try: main()
    except Exception as error:
        print(json.dumps({'ok':False,'error':{'message':str(error)}}))
        raise SystemExit(1)
