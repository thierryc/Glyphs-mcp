# Local releases of Glyphs MCP

Build, test, sign, notarize and upload on the maintainer’s Mac. GitHub Actions deploys documentation, not release artifacts.

The prior stable baseline is Glyphs MCP Desktop **2.3.0/build 68**, under signed tag `v2.3.0`, with twenty-one data/action tools plus one optional read-only display tool, eleven managed skills, coordinated bridge/sidecar version `2.3.0`, interface revision `1` and bridge protocol `1`. Curve Inspector remains 0.5.2 and Reference Inspector remains 0.1.0. The final full gate passed 3,155 Python tests (two skipped), 304 desktop tests and documentation/package checks. Signed/notarized distribution, exact signed 2.2.0 → 2.3.0 VM upgrade, reminder and component-update checks passed. Intel execution used Rosetta. See [2.3.0 qualification](../V2.3.0-RELEASE.md). Keep prior tags and artifacts intact.

Historical prerelease guidance remains in the
[archived beta release plan](https://github.com/thierryc/Glyphs-mcp/blob/v2.0.0/BETA-LAUNCH.md).
The Glyphs 4-only payload has twenty-one data/action tools plus one optional display tool, twelve managed skills, two optional
inspectors, the Cursor plugin and private Python runtimes for Apple Silicon and
Intel. Beztrace uses a separate optional managed download outside Install All,
qualified for Apple Silicon/macOS 26.6.2 or later. Diffenator is deferred and absent
from Setup; no Diffenator runtime is distributed.
Glyphs 3 remains available through its separate pinned v1.11.0 release
at v1.11.0 / 13ca805; it is not packaged in v2.

## Current release record

The 2.3.0/build 68 release adds clear component-update reminders, primary pending
Update actions and qualified Beztrace integration. Its signed feed points to the
verified public GitHub archive. Automatic sidebar count suppression remains off
because baseline alerts did not reproduce in the VM. See [2.3.0 qualification](../V2.3.0-RELEASE.md)
before planning another release.

## Published patch

The prior patch is **2.3.1/build 69**, with optional development skills and
positive connection setup guidance. The complete gate, signing, notarization
and public-download checks passed. See [2.3.1 qualification](../V2.3.1-RELEASE.md).

## Published 2.4.0

Stable **2.4.0/build 71** is signed, notarized and published with task management, expiry and source-bound typed exports. The source identity and all host manifests are coordinated. See [2.4.0 qualification](../V2.4.0-RELEASE.md) for checks and retained limits. Keep its signed tag, assets and feed bytes immutable; prepare later releases separately.

## Published 2.5.0

Stable **2.5.0/build 73** adds Path Doctor, measured Pen-point guidance,
catalogue delivery, Codex identity/setup/progress, persistent toolbar status and
native metadata recovery. The universal app, payload and DMG are signed,
notarized and stapled. Final artifact and public-download checks passed before
signed-feed promotion. See [2.5.0 qualification](../V2.5.0-RELEASE.md).
Build 72 remains an unpublished superseded local candidate.

## Prerequisites

Use Xcode, Git, authenticated GitHub CLI, a Python 3.14 development environment,
the locked private runtime caches, and a Developer ID Application certificate.
The default signing identity is Thierry Charbonnel (N9U29A4T8J).
Set `PYTHON_BIN` to the absolute path of the development Python executable.

Notarization reads the existing Keychain profile `gmcp-notary`; override it
with `NOTARY_PROFILE`. Create a profile using `xcrun notarytool
store-credentials` when necessary. Keep credentials in Keychain, never in the
repository or release assets.

## Versioning and verification

### Small stable updates

For a bounded Python/plugin change such as 2.0.3, use the existing release
pipeline directly. A beta is optional. Keep Swift implementation and installer
architecture unchanged unless the defect requires changing them.

1. Set the stable version and next app build with `scripts/bump_version.py`,
   then synchronize the managed skills. Preserve prior release artifacts.
2. Run tests for the changed behavior, package/identity checks, and one native
   disposable-font smoke test when native behavior changed. Reuse recorded
   evidence until relevant code changes invalidate it. Run Swift tests, the VM
   matrix or the full local gate when their affected implementation or a
   concrete unresolved risk warrants them; do not repeat them solely for a
   patch version or channel change.
3. Build once through the existing Release/signing/notarization scripts and
   prepare the signed update ZIP. Verify the final signatures, tickets, package
   identities and checksums. These artifact checks remain mandatory.
4. Install locally, verify the loaded revision, and stop before publication
   unless publishing is explicitly authorized.

The focused gate is explicit and checks the baseline before testing:
`scripts/run_local_release_tests.sh --focused --base-ref v2.0.2-build58`.
It refuses changed Swift/native sources, dependency inputs and Xcode configuration
changes beyond version/build metadata. The full gate remains the default.
Keep the focused test list matched to each patch's changed behavior; a passing
list is not evidence for a component it does not exercise.
When publication is separately approved, `publish_release_assets.sh
--tag v2.0.3 --focused-tests v2.0.2-build58` selects that same gate; signature/notarization and
artifact checks are unchanged. For a DMG build without Finder automation, use a
build-only Python environment with `scripts/dmg-layout-requirements.txt`
(`pip install --require-hashes -r scripts/dmg-layout-requirements.txt`) and set
`GMCP_DMG_LAYOUT_PYTHON` to that environment's Python executable. The writer
creates fresh icon/window records and a background alias for the actual mounted
volume. Copying `.DS_Store` from another DMG is rejected because its alias may
reference the wrong volume. Inspect the final mounted image before publication.

Keep a short release record containing changed behavior, focused checks,
retained native evidence, artifact identities and untested limitations. A
metadata-only transition from a tested beta candidate to stable needs identity
and packaging checks, not another full behavioral qualification.

Read `scripts/desktop_release_identity.py` and `release.json` first. The helper
is the source of the release label, beta number, build, tag and channel URLs.
Use `scripts/bump_version.py --dry-run --beta N --installer-build BUILD X.Y.Z`
before applying a beta bump; omitting `--beta` selects a stable release. For a
final release use a new higher build and its separate qualification.
Align the bridge’s project version, installer marketing version and four
host plugin manifests. Increment the installer build for a new candidate.
The bridge protocol `1`, lean interface revision `1`, negotiated MCP transport
version and pinned Glyphs 3 version are separate. See
[version and identity](../content/reference/version-identity.mdx).
The installer’s displayed project version and build come from its bundle.

```sh
PYTHON_BIN=/absolute/path/to/python scripts/run_local_release_tests.sh
```

The default full local gate prepares shared dependencies and checks two independent payload
builds before running the full Python, desktop and documentation suites in
parallel. Desktop `test` already builds the Debug app; verification uses that
exact app without a second build. Xcode defaults to four compiler jobs to limit
contention when VMs are running; set `GMCP_XCODE_JOBS` to change it, or pass
`--serial` to run the same suites sequentially.

Each invocation uses fresh payload/DerivedData directories and keeps lane logs,
exit codes, timings, candidate metadata and the successful input fingerprint in
`build/release-test-run.*`. A checkout lock prevents overlapping gates. Source
edits during a run invalidate acceptance. Each full-profile invocation runs the full suites;
signing and native/VM acceptance apply to the exact final distribution bytes.
The desktop distribution wrapper delegates dependency preparation to its builder
so shared dependencies are verified once per build.

The local gate checks the complete Python and installer suites, skills, docs,
tool contracts, deterministic unsigned payload builds, offline startup for
both private runtimes, source metadata and whitespace. Preserve the reviewed
disposable-font acceptance evidence and original-source hash separately.

## Build and sign

```sh
scripts/build_installer_app.sh
scripts/notarize_installer_app.sh
scripts/make_installer_dmg.sh
scripts/verify_release_artifacts.sh --tag v2.0.3 --write-checksums
```

The Release installer is universal. `release_payload.py` discovers every
Mach-O file, including Python extensions, shared libraries, both glyphs-cli
executables and all plug-in loaders. It rejects paths escaping the payload,
removes old signatures, signs native files with secure timestamps and hardened
runtime, then seals code bundles from the inside out. Only glyphs-cli receives
`disable-library-validation`, because it loads the user’s separately signed
Glyphs framework. This entitlement is not applied to the installer or Python.

After signing, the release tool regenerates bridge, companion and runtime
identities in the lean manifest, then the outer payload identity. The bundled stable Beztrace 0.2.1 engine is
signed separately in the exported app; its integration-copy provenance and checksum
inventory are refreshed and verified before sealing the app and again in the
extracted release ZIP. The source distribution is preserved unchanged. Installer
verification remains exact; signing is never performed during installation.

Notarization submits an expanded payload ZIP so Apple can inspect all nested
code. The accepted tickets are stapled to the Glyphs 4 bridge and both
companions. Identities are refreshed again after stapling. The payload is
compressed into the app’s sealed `Payload.gmcparchive`; the app is re-signed,
notarized and stapled, then the DMG is signed, notarized and stapled.

The final verifier checks Developer ID, team, hardened runtime, timestamps,
Gatekeeper acceptance, all nested signatures, component identities and
signature-preserving installation copies. It also checks the extracted app
ZIP. For stable releases it checks that the versioned/latest DMGs are
byte-identical. Beta artifacts use their prerelease suffix and must not include
`Glyphs-MCP-latest.dmg`. Run the private
runtime startup and native regression checks against the signed payload too.

`CONFIGURATION=Debug` is refused by the distribution builder.
`SKIP_NOTARIZATION=1` creates deliberately named non-release artifacts and
is refused by the publisher.

## Desktop update discovery

Sparkle 2.9.6 is checksum-pinned in `third_party/sparkle.json`. Its separate Ed25519 private key remains in Keychain under account `cx.ap.glyphsMcp`; the public key is in Info.plist. Never export private keys into the repository or release assets.

Run `scripts/build_desktop_release.sh` for the signed/notarized app, DMG and local update candidate. The product is `dist/installer-app/Glyphs MCP.app`. `dist/desktop-update/` contains the signed versioned ZIP, signed appcast, SHA256SUMS and an unpublished candidate record. The Xcode scheme remains GlyphsMCPInstaller. Sparkle nested apps, XPC services and frameworks are signed inside out with their entitlements preserved.

The 2.0.3/build 59 release selects `https://raw.githubusercontent.com/thierryc/Glyphs-mcp/main/appcast.xml`; archives use tag `v2.0.3`. The public stable feed serves 2.0.3 after verified archive publication. Advance it only after final qualification and verified public archives. The preserved Beta feed uses `lit/v2-beta/appcast.xml`. Resolve these values from `desktop_release_identity.py`; do not hand-copy the stable feed into a beta build. Automatic checking is enabled by default and can be disabled in Settings and installation is user initiated. Both the feed and archive must verify before extraction. Follow [Sparkle distribution guidance](https://sparkle-project.org/documentation/).

Both beta and stable publishers now prepare the versioned Sparkle ZIP and signed appcast. Uploads and SHA256SUMS use the shared `release_asset_inventory.py` inventory. Stable retains its versioned/latest DMGs and compatibility app ZIP. `prepare_desktop_update.py --verify --app "dist/installer-app/Glyphs MCP.app" --output dist/desktop-update` checks channel/build/enclosure identity, candidate hashes, both signatures and the archive’s app contents before upload. Exact signed upgrade acceptance remains a separate gate.

Publication is a separate approved step. Publish verified archives first, then the exact signed appcast. Never edit signed feed bytes. GitHub Actions do not publish release artifacts; the separate Pages workflow deploys documentation on every push to `main`. Follow the [v2 launch sequence](../V2-RELEASE.md) so website release claims follow verified public downloads. Keep v1 documentation and download guidance intact; the legacy installer updater is not the desktop updater.

Application replacement and component migration are separate recoverable stages. A new manager must remain usable with previous components if migration fails. Test an actual signed older-to-newer update, invalid signatures, interrupted downloads, cancelled Glyphs closure and failed component migration before release.

The shared process control lock covers replacement startup as well as Stop and port changes. Recovery stops replacement code before restoring files. If safe stopping fails, retain the recovery journal instead of replacing files under a running process. The same sidecar service label is associated with `cx.ap.glyphsMcp`; no second supervisor is installed.

## Required download and update checks

Run these checks for every stable or beta release, including patches and
reused release artifacts. They are separate from the full native test matrix.

1. **Before publication**, ask the maintainer to open VirtualBuddy and start the
   disposable macOS release-test VM if it is unavailable. Confirm that the
   guest can launch Glyphs with a valid license or active trial. Quit any other
   Glyphs MCP copies in the guest and record the installed app path. Use the
   previous published app for the channel and the exact signed candidate ZIP on
   a private signed feed. Open the older app and use **Check for Updates → Install and
   Relaunch**. Verify that the new app launches and matches the expected version,
   build and signature. Run the component **Update** in Setup and check the
   installed receipt and running bridge and sidecar identities. For a supported
   legacy-to-v2 migration, also exercise the older in-Glyphs update panel.
   **View Release** must offer the correct desktop installer, and any
   **Prepare Update** action must lead to a usable update or clear installer
   guidance. Check that it does not request a legacy ZIP for a desktop-only
   release. An unavailable VM or a failed upgrade leaves this gate pending.
2. **After publishing the GitHub assets, before promoting the channel feed**,
   download every asset using its public browser URL without signing in. The
   publisher runs this check automatically and compares the downloaded size and
   SHA-256 with the verified local files. To retry the read-only check, pass the
   published release JSON and the same local files to
   `scripts/release_discovery.py --tag TAG --published`. Verify the exact DMG link
   that will go in the release notes, docs or forum. In a clean VM snapshot,
   open that downloaded DMG, launch the desktop app and complete a fresh Setup
   install.
3. **After feed promotion, before announcing completion**, fetch the hosted
   appcast and compare its bytes with the verified signed appcast. From the
   previous published app in VirtualBuddy, use **Check for Updates → Install
   and Relaunch** against the actual public channel. Confirm the relaunched
   process uses the updated bundle at the recorded path and read the version and
   build from that bundle. Record the DMG URL and checksum, channel feed URL,
   app path, previous and new builds, and VM results in the release record.
   Report a failed or blocked check before calling the release verified.

## Recovery

If Apple rejects a submission, retrieve its log with `xcrun notarytool log
<SUBMISSION_ID> --keychain-profile gmcp-notary`. Repair the cause and rebuild;
do not bypass verification. A partially uploaded draft stays private. Inspect
its exact state before removing a failed draft or starting a new release.
Never replace a distributed artifact to bypass the empty-draft gate. For a beta,
use a new beta number and higher installer build; for stable, use a new release
version and higher build. Requalify the resulting artifacts.

### Separate app output for a follow-up build

Set `INSTALLER_APP_OUTPUT_DIR` to an absolute directory when running
`build_installer_app.sh` and `notarize_installer_app.sh` to preserve an earlier
signed build. Use the same directory for both commands. The default remains
`dist/installer-app`. Build 58 of 2.0.2 is prepared in
`dist/installer-app-build58`; it does not replace the published build 57.

Build 58 is published under signed tag `v2.0.2-build58`. `release.json` binds
`artifactBuild` to the Xcode build, giving follow-up stable artifacts distinct
names while preserving the numeric app/product version and prior release tags.
The stable feed points to the build-58 ZIP only after public digest verification.
