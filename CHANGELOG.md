# Changelog

## 2.11.0 — build 101

- Added the managed Glyphs Spacecraft skill for spacing and kerning with a local Spacecraft 2 installation. Added Glyphs Incremental Webfonts to the community skill catalog.
- Status distinguishes deferred Diffenator distribution from a missing or invalid runtime. Deferred comparisons no longer trigger installation advice.
- Added compact kerning proofs and a usage view in Tasks. Repeated proof pages reuse ranked language pairs and check each returned glyph’s Unicode binding.
- Reduced `list_tasks` response sizes by making the full history index opt-in with `include_index=true`. Open tasks still appear on every page.
- Moved history checks outside workflow locks and limited how long background checks wait for Glyphs. The sidecar now backs off when Glyphs is unavailable at startup.
- Reduced repeated health checks and moved desktop polling and response decoding off the main thread.

## 2.10.1 — build 100

- Fixed the Glyphs Python check on macOS when no Python framework preference is saved. Beztrace setup can now find and verify the default Python installed through Glyphs’ Plugin Manager.

## 2.10.0 — stable release, build 99, 1 December 2026

- After successful component changes, Setup removes older completed installer backups and keeps the rollback copies referenced by the current and preceding installation receipts.

## 2.9.1 — stable release, build 97, 28 November 2026

- Beztrace setup shows the Python verifier’s error when the check fails and lets you copy the message or retry the check.
- On the first manual launch, Glyphs MCP shows a one-time “Hello, I am here.” bubble beneath its macOS menu bar icon as soon as the icon is visible. The current app keeps keyboard focus. Click outside to dismiss the bubble, or click the icon once to dismiss it and open the usual menu.

## 2.9.0 — stable release, build 96, 20 November 2026

- Added a post-update wizard for verified Glyphs components and managed agent skills, with a manual Setup option. Newly shipped optional items, including catalog skills, require opt-in.
- Added separate quit, install, progress, and retry steps. **Save and quit Glyphs** uses Glyphs’ native save-and-quit command for open fonts.

See the [2.9.0 release notes](V2.9.0-RELEASE.md).

## 2.8.2 — stable release, build 95, 19 November 2026

- When Glyphs 4 quits, the health panel identifies the last footprint before quit and its sample time. Editing guidance disappears from the panel and the copied Markdown report.

See the [2.8.2 release notes](V2.8.2-RELEASE.md).

## 2.8.1 — stable release, build 94, 18 November 2026

- Update a skill from its card, or choose which agent and project copies to update.
- Refresh Tasks with ⌘R. If the request fails, the list keeps the last successful result and its timestamp.
- Inactive workflows move to History when the sidecar confirms that work and recovery have ended. Closed tasks leave History after 30 days. Job receipts and recovery evidence remain available.

See the [2.8.1 release notes](V2.8.1-RELEASE.md).

## 2.8.0 — stable release, build 93, 18 November 2026

- Set up Glyphs MCP and global skills for detected Antigravity App and IDE installations, with separate connection and skill status in Setup.
- Install and repair the Beztrace plug-in and its included tracing engine together from Companion Plugins.
- Include the Glyphs Switching Shapes skill for Alternate layers and export-specific substitutions.
- Add German, Spanish and Brazilian Portuguese to the desktop app. Complete French and Simplified Chinese coverage across menus, dialogs, error messages and accessibility labels.
- Show available skill updates in the sidebar and add a **Review Skill Updates** filter. Verify staged managed updates, retain backups and record completed copies so a retry can resume after a failure.
- Explain what **Dismiss This Reminder** does and where to find component updates afterward.
- Count only Working and Waiting tasks in the Tasks badges. Preserve the last loaded task list on refresh failure and show **Server stopped** only when a failed connection is corroborated by the process check.
- Expand Small and Petite Caps guidance for continuing, refining and auditing existing work, including per-master petite-cap heights and protection for manual corrections.

See the [2.8.0 release notes](V2.8.0-RELEASE.md).

## 2.7.0 — stable release, build 91, 10 November 2026

- Group health readings in Setup and copy them as Markdown from Setup or the macOS menu bar.
- Narrow the desktop sidebar and add a Notes-style header with Liquid Glass controls and softer shadows on macOS 26.
- Use one dashboard title style and a scroll fade to white in light mode. Setup opens directly on the server status.
- Show Glyphs responsiveness separately from system memory pressure, express its footprint as a share of installed RAM, and tailor agent guidance to the operation.
- Keep the menu bar summary to three dot indicators for MCP connection, Glyphs 4 and Glyphs footprint.
- Use green for light and moderate footprints, orange for heavy footprints, and red for critical pressure or severe response delays.
- Reduce space around the Tasks list and show recorded task outcomes and remaining decisions. Release stopped-script reservations only after terminal bridge evidence confirms recovery is no longer pending.

See the [2.7.0 release notes](V2.7.0-RELEASE.md).

## 2.6.0 — stable release, build 76, 9 November 2026

- Add Glyphs Small and Petite Caps to derive editable Latin caps from uppercase with a reviewed pilot.
- Add passive Glyphs Health snapshots and automatic agent advisories.
- Defer new expensive work under critical pressure or delayed native dispatch,
  preserving queued intent, idempotency and recovery.
- Add companion health details and a shared configurable soft font warning.
- Keep status reads independent of native execution and job reconciliation.
- Fit selected polygon outlines to editable curves with a measured error limit and coordinated master edits in Path Doctor.
- Release eligible abandoned preview reservations so later tasks can proceed. Keep recovery available for edits that may have run.
- Move stopped tasks to Finished when pending work, native ownership and usable recovery have ended. Preserve the recorded outcome and show any action that still needs attention.
- Manage Skills copies across projects, by agent, or in a specific project. Show verified versions and highlight available updates.
- List only local project copies in Skills, with visible update and remove actions. Flag unavailable project folders in Skills and My Project.
- Explain which skills come with the Cursor plugin and link to its controls in AI Agents. Show independent catalog versions, tested agents and GitHub feedback links.
- Confirm the configured MCP endpoint before enabling Copy URL in Glyphs. Keep the port field in desktop Settings in sync while preserving edits in progress.

See the [2.6.0 release notes](V2.6.0-RELEASE.md) for compatibility and qualification.

## 2.5.0 — stable release, build 73, 31 October 2026

- Add live read-only path diagnostics and an explicit closed-seam outline operation.
- Preserve native stroke profiles, attributes and precision through guards and recovery; rebuild native metadata containers so Glyphs can read restored user data.
- Add the Glyphs Path Doctor skill, original generic regressions and native qualification.
- Add correspondence-first Pen-point cleanup guidance and a measured, error-bounded selection helper across masters and native intermediate instances.
- Make Path Doctor discoverable as a checked, downloadable catalogue skill on existing apps; prefer the included canonical payload when a later app bundles it.
- Package the skill with self-contained references and its redistribution licence.
- Advertise the Glyphs MCP icon and website through server and stdio-proxy identity, with readable workflow tool labels.
- Reuse existing enabled Codex plugin connections; preserve custom, disabled, conflicting and freshly edited settings instead of creating a shadowing standalone connection. Discover the CLI bundled with Codex/ChatGPT desktop hosts.
- Show measured callback progress where available, indeterminate whole-script activity, finishing phases and retained partial-failure counts. Keep notifications scoped to each request and independent of execution or recovery.
- Use compact light/dark workflow cards with detailed source and target information behind Details; keep warnings, recovery consequences and existing action guards visible.
- Keep server status visible in the top-right toolbar across views and with the sidebar hidden; open Setup from the indicator and avoid a duplicate toolbar background on macOS 26 and later.
- Keep fill/smoothness separate and hold conflicting profiles or unsupported references.
- Limit repair to the qualified native host; document native Save precision limits.

Coordinate the app, bridge, sidecar and four agent manifests at 2.5.0/build 73,
with 13 managed skills, 22 tools, interface revision 1 and bridge protocol 1.
The universal app, DMG and signed update feed are published after frozen-source, native, signing/notarization and public-download checks. See `V2.5.0-RELEASE.md` for qualification and retained limits.

## 2.4.0 — stable release, build 71, 27 October 2026

- Keep typed exports bound to verified live and saved instance identities after native recovery regenerates IDs; reject ambiguity or source drift without saving or rewriting the font.
- Add Glyphs Hinting to the managed skill catalog, with source/binary hint inventories and controlled rendering comparisons.
- Show task creation dates in the list and start, last-activity and expiry times in details.
- Add Settings → Tasks with a one-day default for inactive-task expiry. Retain unknown outcomes and diagnostics, stop old queued intent, and preserve active work and available recovery.
- Simplify Tasks into Needs attention, Active and Finished, with clear Working/Waiting states and separate result and recovery information.
- Scope stopped script recovery to its owning document so independent font work can continue. Preserve same-document decisions and active execution, cleanup and uncertain-outcome protections.
- Explain blocker ownership, affected fonts and next actions; add View blocking task in the native app.
- Accept busy requests as Waiting and resume them automatically when Glyphs is ready. Preserve order within each font, allow independent fonts to proceed, and keep queued requests inspectable and cancellable during native work.
- Show successful preservation of existing skills as information under Configured, with a positive setup summary. Keep actual configuration failures distinct.
- Preserve retained snapshots during operation pruning and show lost or unavailable recovery accurately.
- Keep partial failures, incomplete typed recovery and export destination conflicts visible. Fold associated internal steps into their request and permit independent staged-export publication.
- Update English, French and Simplified Chinese task copy and synchronized agent guidance.
- Coordinate app, bridge, sidecar and host plugins at 2.4.0/build 71. Keep 22 tools, 12 managed skills, interface revision 1 and bridge protocol 1; negotiate the additive tasks.document-recovery.v1 capability.
- Publish the signed, notarized universal app, DMG and signed update feed after 3,267 Python tests, 312 desktop tests, 37 isolated native checks and public-download verification. Prior releases remain intact. See [qualification](V2.4.0-RELEASE.md).

## 2.2.0 — in preparation, build 67, 19 October 2026

- Prevent Setup subprocess capture from exhausting Swift worker threads before launching the Python check, including on small virtual machines.
- Keep the sidebar palette title compact by removing its explicit version suffix, fixing the duplicated version reported in [#62](https://github.com/thierryc/Glyphs-mcp/issues/62). Version details remain in server settings.
- Replace the menu-bar popover with a native macOS menu, preserving live status information, the unread task badge, service-control guards and all existing actions.
- Add a full-height native Tasks view for open workflows, blockers and recently closed tasks; remove Recent Tasks from Setup and provide task access from the sidebar, app and status menus, and Dock.
- Show captured Codex conversation links when reliable. Keep selectable Review / Close task prompts and a compact copy control for Claude Code and missing conversations; ordinary workflow decisions remain in the agent.
- Provide guarded Recovery Options for abandoned workflows with explicit consequences, a separate close control and existing server revision/token checks. Archive eligible orphaned interrupted records as Unverified, retaining diagnostics.
- Clear closed history with a reversible grace period. After 30 days, remove eligible cleared summaries while protecting open tasks, recovery, diagnostics and Unverified outcomes.
- Explain history retention in its confirmation dialog without repeating the policy below the task list.
- Add read-only `list_tasks`, bringing the public catalog to twenty-one data/action tools plus the optional read-only card-display tool. Preserve interface revision 1 and bridge protocol 1.
- Compare PNG, JPEG and WebP changes in every project with native Before / Both / After controls, a draggable divider, shared zoom controls, transparency support and explicit missing-version feedback. Preserve original files and the Git index.
- Open projects in a full-height Diff view with a resizable file list. Move font sources, project settings and external-tool actions into Config, preserving the current diff when switching views.
- Create verified `.glyphspackage` copies from saved `.glyphs` sources in Config, independently of Git status. Keep originals, refuse overwrites, verify native round trips and disclose possible omission of per-glyph modification timestamps.
- Document native sidebar predicate contexts and their bounded verification evidence.
- Use fixed glyph/layer/surface manifests for automated edits and capture intentional selection once. Add an explicit-target script example and an isolated sidebar-count experiment; all twenty VM runs passed, but the alert did not reproduce, so automatic count suppression remains off.
- Coordinate desktop, bridge, sidecar and four host plugin manifests at 2.2.0/build 66. Signing, notarization, installation, native/upgrade qualification and publication remain separate; see [the preparation record](V2.2.0-RELEASE.md).

## 2.1.0 — stable release, build 63, 15 October 2026

- Preview every project template before creation with a folder tree, selectable text and image contents, and project-name substitutions matching the files copied into the project.
- Adopt the new Glyphs MCP app icon for client integration assets.
- Unify bundled and optional skill display titles under “Glyphs …”; preserve stable invocation identifiers and development links.
- Synchronize readable catalog metadata, improve respacing discovery, and correct stale prompts and native snapshot-recovery guidance.
- Refresh installed skill packages with backups; retire recognized obsolete global instructions and prepare self-contained optional skill sources.
- Organize historical planning documents and report navigation, preserving qualification evidence and published artifacts.
- Prefer grouped native questions for decisions and missing information, and conversation feedback for routine progress, success and errors. Keep one optional card for useful evidence, inspection, substantial reports or recovery controls.
- Separate workflow data/action tools from the read-only `show_edit_workflow` renderer, bringing the catalog to twenty data/action tools plus one optional display tool. Ordinary workflow operations no longer open cards automatically.
- Reuse action buttons for short working/completion feedback, preserve their size, and finish with a slower fade. Keep icon spacing and compact countdown presentation consistent; disable Automatic Keep before native questions.
- Use Keep, Save and Restore result buttons with Save emphasized, visible recovery consequences and persistent completion receipts. Keep action descriptions accessible without hover tooltips; typed recovery remains Undo these changes.
- Align current documentation and packaged skills with the [conversation UI guide](docs/conversation-ui-directives.md), including explicit countdown eligibility and Keep without saving.
- Publish the signed/notarized/stapled universal app, disk image and signed update feed. The full gate passed 2,980 Python tests (two optional skips) and 270 desktop tests; exact signed runtime, manual VM upgrade and native export checks passed.
- Coordinate desktop, bridge, sidecar and agent packages at 2.1.0. Release checks and retained local acceptance are recorded separately in [the release record](V2.1.0-RELEASE.md).

## Source follow-up — 12 October 2026

- Reconcile development source with published 2.0.4, retain qualification evidence and separate optional macro iteration from the eleven managed skills.
- Refresh README, installation/troubleshooting, website and agent-package release guidance; add upgrade directions, external page copy and next-development priorities.
- Remove explicitly recognized compiler caches while preserving results, release artifacts and development runtime inputs. The signed v2.0.4 tag and assets are unchanged.

## 2.0.4 — stable release, build 61, 12 October 2026

- Detect the official default Glyphs Python when no framework preference is saved; preserve explicit selections.
- Show the selected Glyphs application and detected Python. Offer an application selector only when multiple Glyphs 4 copies are detected.
- Add an explained Install anyway option after a failed readiness check; unavailable scripting still requires repair in Glyphs.
- Move readiness information into Setup and add correlated application, preference, interpreter and installation diagnostics.
- Use private-runtime FontTools/HarfBuzz for export verification, retaining native compilation with the default Glyphs Python.
- Publish the signed/notarized/stapled universal app, disk image and signed update feed. Full checks passed 2,952 Python tests (two optional skips) and 263 desktop tests; exact signed VM installation, six static export combinations and live checks passed. See [qualification](V2.0.4-RELEASE.md).

## 2.0.3 — stable release, build 59

- Run already-authorized scripts after preparation without a forced Save; retain explicit preview review and pre-run memory recovery.
- Add save-free `open_edit_tab` and independent unsaved `duplicate_document` copies, bringing the contract to twenty tools.
- Explain Curve Inspector no-change outcomes and expose the agent package skills digest.
- Retain the coordinated bridge/sidecar update and separately recorded signed/native evidence. See [qualification](V2.0.3-RELEASE.md).

## 2.0.2 — local development candidate, build 57

- Simplify shared edit cards with concise requests, one View details disclosure,
  main choices and More options. Reconcile outdated choices across visible cards,
  hide unavailable controls, and retain matching text-only choices and recovery.
  Preserve the 30-second automatic Keep default with a separate Pause countdown
  control; background state checks do not restart an unchanged countdown.
- Clarify supplemental skill actions and detect existing agent-specific and linked
  copies. Update/remove preserve backups and external linked folders.
- Keep packaged tool metadata aligned with the eighteen-tool wire contract.
- Present initialization status while discovery, payload extraction and verification
  run in the background. Setup and Skills share verified payload resolution.
- Add `compare_fonts` as the eighteenth MCP tool, with immutable compiled TTF
  inputs, cancellable Diffenator processing and verified HTML report publication.
- Add optional managed Diffenator/Beztrace Setup cards and transactional installation
  support. Downloads await separately signed and qualified distributions.
- Prepare persistent Beztrace engine configuration as a separate companion overlay.
- Refresh the pinned SDK and offline corpus, including separately attributed
  official web snapshots. Existing native qualification retains its original scope.

This entry records the local preparation stage. The subsequent signed stable 2.0.2 release and its separate acceptance are recorded in [2.0.2 qualification](V2.0.2-RELEASE.md); the preparation details above retain their original scope.


## 2.0.1 — skills catalog and focused setup, build 56

- Add `open_document` for native Glyphs sources, with retained retry keys and reuse of already-open fonts without reloading unsaved edits. The catalog now has seventeen tools; protocol and interface revision remain 1.
- Add `close_document` with explicit Save/Discard choices, verified Save-and-Close, pending-job protection and retained outcomes that preserve later edits on retry.
- Add `activate_document` for an exact font window and `import_document` for UFO/OTF/TTF. Imports preserve their source and require native Save As; compiled imports report decompilation limitations.
- Add Companion Plugins, AI Agents and Skills below Setup; share component and connector operations across overview and focused pages.
- Browse included, curated and reviewed community skills with a cached/offline catalog and personal public-GitHub imports.
- Install supplemental skills into shared Codex/Cursor or Claude Code personal/project folders; keep edited content, backups and recoverable ownership receipts.
- Export complete skill ZIPs for guided ChatGPT/Claude uploads; installing instructions does not establish access to the local Glyphs bridge.
- Add compact text cards with short workflow goals, installation badges and a separate detail view for instructions, source and requirements.
- Create the separate GitHub contribution catalog, schema, submission forms, starter and non-executing validation checks.
- Preserve eleven bundled skills, existing tool behavior and Setup installation paths. See [2.0.1 release preparation](V2.0.1-RELEASE.md) for validation and remaining distribution checks.

## 2.0.0 — stable release, build 55

- Publish signed and notarized stable build 55, with a build above every preceding
  Beta. See [release qualification](V2-RELEASE.md) for scoped native acceptance and
  remaining minimum-OS and hardware limits.
- Retain the thirteen-tool/eleven-skill interface and scoped Beta native fixes.
- Guide official Plugin Manager Python setup, check readiness without writing
  bytecode into the Glyphs app, and add first-launch Welcome with menu replay.
- Preserve connector configuration ownership and wrap narrow comparison controls.
- Bundle stable Beztrace 0.1.1; link separately to its independently signed and
  notarized Glyphs companion 0.1.0/build 15. Install All excludes that plugin.
- Preserve published Beta downloads and v1 documentation; the Beta feed also
  delivers the verified stable update to existing beta installations.

## 2.0.0 Beta 12 — in preparation, 2026-09-30, build 54

- Prepare release identity `2.0.0-beta.12` and installer build 54.
- Align current release guidance and metadata checks with Beta 12; runtime
  behavior is unchanged by this preparation.
- Preserve published Beta 11 assets, its signed appcast and qualification records.
- Fix exact group-first kerning Undo routing to the active matching glyph's
  history, with the prepared group representative as fallback. Sonoma 14.6.1
  Edit-menu Undo/Redo retests pass for fractional group/group set, group/glyph
  zero and group/group removal; wider native release qualification is pending.

## 2.0.0 Beta 11 — 2026-09-30, build 53

- Begin the next beta with release identity `2.0.0-beta.11` and installer build 53.
- Align current source, packaging and release guidance with Beta 11 while
  preserving the published Beta 10 assets and qualification records.
- Publish the signed and notarized Beta 11 prerelease and exact signed beta feed
  after verifying all public downloads. Stable Latest remains v1.11.1.

## 2.0.0 Beta 10 — 2026-09-30, build 52

- Add `create_document` to open a new unsaved font with one Regular master and
  instance, configurable units per em, native identities and duplicate-safe
  retries. Save separately as `.glyphs` or `.glyphspackage` using `save_document`.
- Expand the public catalog to thirteen tools and synchronize creation guidance
  across the eleven managed skills and documentation.
- Improve checkpoint selection with explicit latest/reference markers, project
  font discovery, Open/Open all in Glyphs and green/pink comparison colors.
- Bundle the universal Beztrace 0.1.1-dev.4 development engine with provenance,
  licenses and checksums. Sign and verify its release copy with the desktop app;
  the independent Glyphs plugin remains separate from Install All.
- Align desktop build fixtures and current release guidance with Beta 10.
- Publish the signed and notarized prerelease and verified public assets. Stable
  Latest remains v1.11.1; qualification limits are disclosed in BETA10-VALIDATION.md.

## 2.0.0 Beta 9 — 2026-09-28, build 51

- Add Beztrace to Setup with plugin version, development availability, Glyphs
  requirements, usage guidance and links to its independent engine and setup.
- Keep Beztrace separate from the bundled component transaction and Install All;
  its unsigned plugin is awaiting native qualification and a signed release.
- Publish the signed and notarized Beta 9 prerelease and exact signed beta
  feed. Public downloads and signatures are verified; stable Latest remains
  v1.11.1. Accepted qualification limits are recorded in BETA9-VALIDATION.md.

## 2.0.0 Beta 8 — 2026-09-28, build 50

- Remove the 4,096-surface native-script limit while retaining the complete
  request byte budget, exact targeting and one recoverable workflow.
- Prepare small width and glyph-color edits from their actual scope. Make
  end-of-job cleanup incremental and polling depend on active work.
- Reduce repeated connection discovery, details payloads and unchanged status
  writes while preserving recovery and the existing Keep/Save controls.
- Add opt-in local Git checkpoints on verified MCP saves, durable action
  evidence, whole-font historical restoration, and a Git-enabled font template.
- Integrate checkpoint history into the existing comparison workspace with a
  compact date-grouped picker, readable titles, fixed comparison endpoints,
  and separate Restore and Action details sheets.
- Add exact typed kerning assignments/removals for glyph and group pairs in
  LTR, RTL and vertical directions, preserving zero, fractional values and
  selective recovery. Add bounded language-filtered proof pairs from a pinned
  MIT-licensed dataset; proofing proposes no kerning values.
- Consolidate current guidance and keep twelve public tools, eleven managed
  skills and the Glyphs 4-only runtime. Glyphs 3 uses the separate v1 release.
- Publish the signed, notarized Beta 8 prerelease and exact signed beta feed.
  Public downloads and signatures are verified. Remaining group-pair native
  Undo, pair-card visual and signed-update/migration checks are disclosed in
  BETA8-VALIDATION.md and the release notes.

## 2.0.0 Beta 7 — 2026-09-27, build 49

- Add native Python scripting through the existing job and conversation tools.
  Resolve exact targets, validate without executing, establish a saved baseline,
  run once, then verify results. Whole-font saved-version restoration replaces
  subsequent unsaved edits; external effects are outside its coverage.
- Unify successful typed and script results with Keep changes without saving,
  Save font and the appropriate recovery action. Visible connected result cards
  offer a 30-second automatic Keep countdown and Wait for my answer; text-only
  clients remain manual. Keep preserves native Undo/Redo and does not save.
- Prepare width deltas, Dimensions, glyph colors and coordinate-only outline
  edits from detached native data, avoiding a full-font copy and worker launch.
  Keep guarded application, selective recovery, existing limits and the worker
  routes for complex algorithms, analysis and export.
- Improve eligibility counting, background content detection, compact script
  details, baseline validation reads, immediate readiness and blocked-job
  resolution. Retain twelve public tools and eleven managed skills.
- Align Setup cards to the tallest card in each row, with actions at the bottom.
- Reverse Option-scroll zoom direction in the visual glyph diff view to match
  the requested Mac and Glyphs interaction.
- Add per-template menus with persistent favorites, pinned GitHub source,
  Issues and Star on GitHub links, and Reveal in Finder for local templates.
  Show favorites alphabetically first, followed by all other templates
  alphabetically across built-in, GitHub and local sources.
- Add explicit background-outline reads and edits. Path and layer requests select
  the owning layer's background surface; missing backgrounds fail clearly.
  Existing path guards, previews, native Undo/Redo and whole-job discard apply.
- Add a closed glyph-color action for explicit glyph lists, including orange
  review tags and clearing tags. Preview old and new colors, verify application
  with native Undo, and leave the font unsaved. Custom color labels are preserved
  for manual review.
- Publish the signed, notarized Beta 7 prerelease and signed beta feed, with
  verified public downloads. Keep stable Latest at v1.11.1. Disclose the
  unperformed exact-release signed-update/component-migration test.
- Remove generated build outputs after publication, preserving source worktrees,
  installed components and historical qualification evidence.

## 2.0.0 Beta 6 — 2026-09-22, build 48

- Add the shared MCP Apps conversation workflow and three additive tools, with
  complete text fallback. Save and continue verifies one prerequisite save and
  resumes the retained edit; the resulting edit remains unsaved. Preview, report
  review, action deduplication, stale controls and restart recovery reuse the
  existing guarded job/save services. Claude text-save and Cursor stale-card
  regressions passed in the actual clients.

- Retain workflow references and action tokens in model-visible text so a later
  conversational save can refresh and complete the existing request. Reconcile
  reopened cards before enabling choices, allow time for host permissions, and
  clear superseded transport errors after a successful state read.

- Expose per-master Dimensions reference notes through bounded live reads and
  a saved-source edit job. Fill unset values freely; require exact conversational
  approval before overwriting or clearing existing values. Apply without Save,
  with native document Undo/Redo and exact discard.

- Enable automatic desktop update checks by default; users can disable them
  in Settings. Launch at login remains a separate opt-in setting.

## 2.0.0 Beta 5 — native jobs, compilation and export, build 47

- Add capability-gated `feature_compile` diagnostics and verified `font_export`
  artifacts without increasing the nine-tool surface. Saved/live compilation
  calls `GSFont.compileFeatures()` behind persisted-state guards; exact static
  and variable instance export calls typed `GSInstance.generate()` only in the
  external worker.
- Add stale-checked feature-block and export-instance discovery, an exact
  automatic-feature-block native action, structural fontTools verification,
  optional bounded HarfBuzz checks, WOFF/WOFF2 packaging and hash manifests.
- Publish artifacts from private staging only through create-only atomic
  directory acceptance, with durable receipts and restart reconciliation.

- Add the capability-gated closed `native_action` catalog without increasing
  the nine-tool surface. Seventeen Glyphs commands now use saved-clean external
  preparation, action-specific property-list hashes, bounded native snapshots,
  exact Undo/Redo, rollback, discard and verified acceptance.
- Publish filtered `nativeActions` negotiation, strict target/argument schemas,
  detailed changed/no-op reports and coordinated routing in the canonical
  skills. Arbitrary Python, menu invocation and selectors remain excluded.

## 2.0.0 Beta 4 — component-aware glyph diffs, build 46

- Expand the lean contract to nine tools with `accept_job` and
  `save_document`. Acceptance revalidates an applied job, saves the entire
  document through the direct synchronous `NSDocument` selector, verifies the
  resulting source hash and persists a receipt before closing rollback. Save As
  is create-only; legacy v1 `save_font` remains isolated and unchanged.
- Add capability-gated, typed outline editing through the nine MCP
  tools. `outline_edit` jobs preserve the saved clean-source workflow,
  preview, native Undo/Redo, rollback and whole-job discard while supporting
  bounded path splitting, node edits and structural path operations.
- Add stale-checked `paths`, `path` and `segment` reads for exact outline
  inspection. The sixth job kind is advertised only when the coordinated
  bridge exposes `outline.edit.v1`; older installations remain compatible.
- Add capability-gated `remove_node` through Glyphs' native keep-shape removal.
  Preparation records removed raw indices and adjusted surviving handles;
  legacy `delete_nodes` remains raw and now reports its contour-geometry risk.
- Distinguish referenced components from native paths in the Project visual
  glyph diff with an appearance-aware 8% neutral fill. Holding Space now uses
  a black silhouette in light mode and a white silhouette in dark mode.
- Keep component references as separate snapshot geometry so counters and
  overlapping components render correctly while outline comparison continues
  to use Glyphs’ complete decomposed path.
- Require one identity-verified schema-3 geometry reader. Bundled payloads are
  validated before selection; installed fallback requires matching receipt,
  sidecar and runtime identities and reports its source without executing an
  unverifiable worker.
- Add quadratic contours, decomposed components, open paths,
  component-inclusive fitting, per-layer warnings, concise error categories,
  expandable details, Retry and an accessible orange/blue legend.
- Match canonical segments independently of contour order so inserted or
  reordered contours do not mark unrelated geometry as changed.
- Preserve the text diff whenever no verified visual reader is available or a
  closed visible outline cannot be produced.

## 2.0.0 Beta 3 — unified Setup, build 45

- Merge the former Overview and Components destinations into one **Setup**
  page. Server status and controls, Glyphs component management, agent
  connections, inline progress, failures and running-Glyphs guidance now stay
  in one place.
- Add **Install All** and **Update All** for the three Glyphs components and
  four connections: Codex, Claude Code, Claude Desktop and Cursor. Preserve
  independent install, update, remove and retry actions on every card.
- Serialize installation through one atomic component transaction followed by
  independent connector operations. A failed connector no longer prevents the
  remaining connections from being configured.
- Package an owned Cursor local plugin with its manifest, assets and managed
  skills. Updates create a backup and replace only a recognized Glyphs MCP
  bundle; removal refuses modified or unowned content.
- Add a reusable **Glyphs MCP Logs** window with source filtering, refresh,
  copy and redacted diagnostic-report actions. Persist bounded installer events
  and combine them with recent server and sidecar logs.
- Make the Beta 3 installer payload Glyphs 4-only. The separate v1.11.0 release,
  source metadata and documentation remain available for Glyphs 3, but its
  plug-in and skills are no longer embedded in the v2 desktop payload.
- Replace the 72-dpi disk-image background with a multi-resolution 1x/2x TIFF
  generated from the vector source for sharp text on Retina displays.

## 2.0.0 Beta 2 — visual Git diff browser, build 44

- Replace the raw Git patch excerpt with a full-height, two-pane browser: a
  native hierarchical file list and an on-demand, read-only diff preview.
  Folder and file rows use Xcode-style disclosure controls and indentation so
  nested package paths remain visually distinct.
- Render UTF-8 source changes with PierreDiffsSwift 1.2.4, `@pierre/diffs`
  1.3.5 and Shiki 4.4.1. Provide unified/split layouts, wrapping, line numbers,
  word changes, syntax color and local light/dark appearance.
- Add Visual/Text previews for individual glyph files inside
  `.glyphspackage` sources. Visual mode uses Glyphs 4's authoritative
  decomposed geometry. Current geometry stays near-black, with lighter neutral
  nodes and handles; the symmetric-difference fill is cyan and changed
  reference geometry is mint. Current outlines, delta segments and fine node
  details use separate screen-stable stroke weights, and the left origin guide
  remains visible while zooming. Anchors and width bands follow the same
  comparison palette. The
  app prefers its own version-matched runtime and worker, so an older installed
  component cannot leave the visual canvas empty.
- Add layer, overlay and guide controls plus ordered previous/reset/next
  difference navigation. Zoom uses 1.25× steps from 25% to 3200%, with the
  Glyphs-style Command shortcuts, actual size, trackpad pinch, Option-scroll
  and temporary Z-tool click zoom. Holding Space shows a pure-black filled
  silhouette, and mouse/trackpad canvas panning uses the inverted requested
  direction. Visual and text viewport state survives
  switching during the app session. Unsupported or failed geometry falls back
  to the text diff with a reason.
- Define the comparison as combined `HEAD` to working tree, including staged,
  unstaged, mixed, added, untracked, deleted and renamed changes without
  mutating the repository.
- Reject binary, invalid UTF-8, symlink and over-2-MiB previews; block remote
  WebView navigation and use nonpersistent data stores.
- Explain the comparison and Glyphs-geometry work beneath the loading indicator
  with reduced-motion-aware progress messages instead of leaving a blank wait.
- Raise the desktop and test minimum to macOS 14. Glyphs 3 remains pinned to
  1.11.0; MCP tools, interface revision, bridge protocol and schemas are
  unchanged.
- Keep the Overview scroll container full-width while centering its readable
  content column, so the scrollbar remains attached to the trailing edge of
  the application window at every supported window size.
- Add a designed 680 × 420 disk-image window with a generated background,
  application icon, Applications alias and explicit drag-to-install guidance.
  The editable SVG source and deterministic PNG renderer are kept with the
  packaging scripts.

Beta 1 history remains below.

## Private lean v2 qualification — September 14, 2026

- Install current OpenType skill routing through existing ownership checks and
  backups; the lean payload now contains eleven managed skills.
- Add focused native precision and qualified Glyphs 4 API guidance. Keep the
  pinned official offline documentation unchanged.
- Qualify the RV02 follow-up on disposable Roboto Slab copies: 150 checks pass,
  none fail and populated-hint coverage remains unverified.
- Retain seven MCP tools, five jobs, existing native Undo/discard and runtime
  identities. No release was published or new script-execution tool added.

See the [qualification index](reports/README.md) for measured evidence, historical
comparisons and remaining limits. This entry records private qualification,
not a new product version or a fresh v1 benchmark.

## 2.0.0 Beta 1 — local preparation, build 43

This was the first desktop beta candidate. The unpublished 2.1.0 designation is
retired; its local development changes are included in this beta.

- Add the permanent desktop workspace with Overview, Components, Projects,
  project templates and menu-bar controls.
- Add project-row menus and shared settings for display names and moved
  folders; removing a recent-project entry preserves the project files.
- Show component cards with descriptions and documentation. Installation
  choices express the desired component state, with reviewable changes.
- Align desktop and companion wording for component removal, server controls
  and app quit. Place Quit Glyphs in the Components step row and clear completed
  quit notices while preserving errors.
- Refresh About and Welcome & Support, including the project introduction,
  support links and centered application icon.
- Use the native square menu-bar button and an exact standard-sRGB #00BBD0
  activity dot.
- Show Beta in the desktop title and version label; use numeric bundle version
  2.0.0 and build 43.
- Isolate the beta template registry, template cache and update feed on
  `lit/v2-beta`.
- Prepare versioned beta downloads, prerelease checks, a tester guide, release
  notes and communication drafts. No public release has been made.

## 2.0.0 — Milestone 6 local candidate, build 29

- Package the initial lean sidecar and bridge with private, locked Python runtimes.
- Simplify installation to Choose, Install and Ready with optional companions and explicit removal.
- Restore all managed installation files on replacement failure; retain recovery journals.
- Add 0.001 font-unit proposal/display tolerance while preserving exact native history.
- Add an event-driven first-launch welcome placeholder and a compact heart button.
- Keep Glyphs 3 pinned to 1.11.0 with separate agent skills.

## 1.11.1 — Runtime path policy and installer process detection

_September 16, 2026_

Glyphs MCP 1.11.1 fixes dependency verification when Glyphs uses an external or
repository-selected Python and a checked package exists in both that
interpreter's user site and Glyphs `Scripts/site-packages`. The fix is generic;
it does not contain package-name exceptions.

### One install and import policy

- A new standard-library-only runtime path policy classifies Python physically
  embedded in a Glyphs app separately from external, repository, python.org,
  and Homebrew interpreters.
- Embedded Python installs into and prioritizes the matching Glyphs
  `Scripts/site-packages`. External Python installs with `pip --user`,
  prioritizes its user site, and keeps the version-specific Glyphs folder as an
  approved fallback.
- The runtime probe, terminal installer, macOS installer, and plug-in startup
  apply the same ordered roots. Preflight and post-install path-plan drift is a
  blocking error.

### Origin and compatibility diagnostics

- The winning package copy determines ABI and architecture compatibility.
  Lower-priority duplicates are reported as non-blocking
  `shadowed_duplicate` diagnostics, including stale native copies.
- Logical and resolved import origins are recorded separately. Symlinks into
  another approved root are accepted; links escaping every approved root block
  with `symlink_escape`, and unrelated imports block with
  `unexpected_origin`.
- Installer summaries distinguish native compatibility, dependency-location,
  dependency-import, and mixed environment failures and include a next action.
- No dependency directory or existing package is automatically deleted, moved,
  or rewritten.

### Exact Glyphs application detection

- The macOS installer now matches running Glyphs processes against the exact
  supported Glyphs 3, Glyphs 3 Beta, Glyphs 4, Glyphs 4 Beta, and ambiguous
  Glyphs Beta application bundle IDs.
- Glyphs 4 Quick Look and thumbnail Finder extensions are rejected even when
  their names contain Glyphs and their short version begins with `4`, so they
  cannot block either installer target.
- Running Glyphs 3 and Glyphs 4 applications continue to block only their
  corresponding target.

### Packaging and validation

- Source and Plugin Manager bundles both include the shared policy and updated
  probe. Bundle and installer-payload validation require both files and reject
  drift.
- Generic fixtures cover external and embedded ordering, fallback selection,
  duplicates, ABI/architecture precedence, allowed and escaping symlinks,
  unrelated origins, path-plan drift, and installer command selection.
- Pure process-metadata regressions cover Finder-extension rejection,
  extension-only process lists, per-target blocking, and every supported stable
  and beta application bundle ID.

## 1.11.0 — Safe live Glyphs scripting

_August 16, 2026_

Glyphs MCP 1.11.0 adds a complementary `glyphs-mcp-scripting` skill for
natural-language, iterative Python work in the running Glyphs app. The MCP
runtime remains unchanged at 87 active tools: 76 model-visible and 11 app-only.

### Live scripting workflow

- Read-only probes inspect live context, ground unfamiliar APIs through
  `docs_search` and `docs_get`, select the appropriate execution context, and
  return bounded output.
- Font mutations and external side effects first return the exact code through
  `snippet_only=true`, explain the target and expected change, and stop for
  explicit approval. Execution is limited to the unchanged reviewed code;
  revisions require renewed approval.
- Verification re-reads affected state through dedicated MCP tools and may use
  `get_document_change_overview`; printed output alone is not accepted as proof.
- Larger layer changes pair `beginChanges()` and `endChanges()` in
  `try/finally`, avoid MCP-driven glyph undo groups, and never auto-save.

### Existing coding skills preserved

- `glyphs-mcp-development` remains the workspace-first workflow for reusable
  scripts and general, reporter, filter, palette, select-tool, and file-format
  plug-ins.
- `glyphs-mcp-outlines-docs` and `glyphs-mcp-italic-first-pass` retain their
  specialized generated-Python fallbacks.
- The `glyphs` router now sends live runs and Macro Panel debugging to
  `glyphs-mcp-scripting`, reusable artifacts to `glyphs-mcp-development`, and
  generic non-Glyphs Python to no Glyphs skill.

### Packaging and validation

- The canonical and synchronized package contract now contains exactly 11
  skills for Codex/ChatGPT, Claude Code, Cursor, and GitHub Copilot CLI.
- The terminal installer and macOS installer payload discover, install, update,
  and uninstall the new managed skill alongside the existing ten.
- Routing, approval-stop, synchronization, installer, and unchanged scaffold
  contracts cover the additive workflow.
- Thirteen prompt/expected-result cases exercise live read-only runs, mutation
  and external-effect previews, Macro Panel output, debugging, reusable scripts,
  Reporter plug-ins, domain precedence, outline fallback, and non-Glyphs Python.

## 1.10.0 — LitSquare metadata and semantic start nodes

_August 13, 2026_

Glyphs MCP 1.10.0 adds a native LitSquare metadata surface, explicit IconGrid
centering policy, and guarded joint start-node alignment across compatible
masters. The catalog contains 87 active tools: 76 model-visible and 11
app-only.

### Semantic start-node alignment

- `review_start_node_alignment` treats one explicitly selected on-curve
  landmark across compatible masters as a joint cyclic-phase problem. The pure
  engine uses normalized semantic evidence and complete cyclic node-type
  sequences; missing, ambiguous, conflicting, open, or incompatible paths stop
  for manual review.
- `apply_start_node_alignment` requires the exact reviewed fingerprint and
  exactly one literal-boolean dry-run or confirmation mode. Confirmed changes
  rotate only closed paths with Glyphs' native `makeNodeFirst()`, verify the
  complete affected layers, roll back every master on failure, and never save.

### LitSquare metadata and IconGrid centering

- Four typed tools read and merge-patch native `com.litsquare` metadata and
  read or atomically set `com.litsquare.role` path attributes.
- Three typed tools read, set, or reset one fixed horizontal center under the
  versioned `com.litsquare.icongrid` layer root. The policy stays independent
  from path roles and artwork geometry.
- The Metadata Inspector adds editable Font/Glyph/Layer JSON,
  multi-selection replacement, and explicit path-role editing. Invalid JSON
  remains visible without mutation; valid writes preserve unrelated data,
  register Undo, redraw, publish change notifications, and never save.
- The new `glyphs-mcp-litsquare-metadata` skill documents the storage,
  selection, dry-run, confirmation, and verification contracts. The shared
  package now contains 10 synchronized skills.

### Candidate and development safeguards

- Italic candidates compare complete topology with bounded first-difference
  diagnostics and align anchors by unique names instead of relying on native
  collection order. Path, node, component, shape-order, anchor, and protected
  metadata changes remain blocked.
- Plug-in scaffolding validates either `NSPrincipalClass` or a unique
  `Principal Classes` list, permits only the release-managed plist
  placeholders, and excludes bundled documentation from executable Python
  validation.
- Catalog documentation now derives its displayed release series and exact
  version from the canonical plug-in plist, preventing generated 1.9 labels
  from surviving a future coordinated version bump.

## 1.9.0 — One-document MCP change overview

_August 11, 2026_

Glyphs MCP 1.9.0 adds an authoritative, memory-only overview of attributable
MCP mutation activity for one live Glyphs document during the current Glyphs
run. It does not edit, save, snapshot, or semantically diff the font.

### Atomic outline micro-edits

- `update_glyph_node_positions` adds a typed, coordinate-only alternative to
  whole-path replacement and generic Python for one glyph/master layer. It
  supports up to 256 explicit nodes across paths, stale-source checks, dry run
  or direct guarded confirmation, full read-back verification, and complete
  rollback without saving.
- The default `font` grid policy uses the effective `font.gridLength`, including
  subdivisions, snaps with deterministic half-away-from-zero rounding, and
  preserves decimals when the font grid is disabled. Arbitrary continuous
  coordinates remain an explicit opt-in and roll back if Glyphs cannot preserve
  them.
- Tunni application now shares the same atomic node transaction and treats a
  disabled font grid as continuous while preserving its public response format.

### Native change review

- **Edit → Glyphs MCP Changes…** opens a separate AppKit utility panel from
  the existing GeneralPlugin. It shows the tracked family and file state,
  session start, retention notice, outcome counts, chronological activity,
  bounded event details, and warnings.
- Open Target navigates to captured glyph targets, Copy Summary writes bounded
  Markdown, and Reset clears only the in-memory ledger after confirmation.
  The panel remains available while the MCP server is stopped.
- Milestone UI strings are localized for English, German, French, Spanish,
  Portuguese, and Simplified Chinese.

### Audit and MCP contract

- A thread-safe process-local ledger binds to the first live font targeted by
  an attributable edit, save, or code operation that indicates an action or
  leaves its result uncertain. It keeps 256 recent events, preserves aggregate
  counts, follows an unsaved document through its first save, and clears when
  the tracked document closes or Glyphs quits.
- Every active edit and save command is covered by a required fail-open result
  observer. It normalizes results as `changed`, `no_change`, `succeeded`,
  `saved`, `failed`, or `uncertain`, then retains only bounded targets and
  summaries for review-relevant events. Generic code is always opaque and its
  source is never retained.
- `get_document_change_overview` adds a versioned structured result and concise
  text fallback under the new `document-audit` category. The catalog contains
  78 active tools: 67 model-visible and 11 app-only.
- Read-only, UI-only, export, preview, dry-run, and unconfirmed planning calls
  are excluded. Results that prove no mutation started are also omitted, while
  failures that may follow a partial mutation, unattributed generic code, and
  cross-document attempts remain visible as review warnings.
- The overview now follows the tracked document when `font_index` is omitted;
  explicitly requesting another open font still returns the stable mismatch
  error.
- Observer exceptions are logged and cannot alter the original MCP result.
- Open-font indices are now enumerated on Glyphs' main thread, so reads,
  guarded edits, and context-aware code resolve the same document when several
  fonts are open. Native GSFont identity now comes from PyObjC rather than
  transient Python proxy IDs, so the overview and panel keep following the
  tracked document as wrappers and indices change. The audit also omits proved
  precondition failures while retaining failures that entered a change batch
  and rolled back.

See [ROADMAP.md](docs/history/ROADMAP.md) for the value/complexity-ranked work that follows;
entries after the 1.9 milestone are directional rather than release commitments.

### Developer testing

- `requirements-dev.txt` now declares repository-only test dependencies,
  including `glyphsLib`, separately from the packages installed into Glyphs.
- `scripts/run_python_tests.sh` preflights Python 3.11–3.14 and missing modules
  with an actionable setup command. Its optional pytest mode isolates the suite
  from unrelated globally installed plug-ins that can disturb Pydantic import
  state; the release gate continues to use `unittest`.

## 1.8.0 — Lean catalog and adaptive curve review

_August 10, 2026_

Glyphs MCP 1.8.0 replaces the former profile-filtered registry with one
catalog-driven MCP surface and extends the clean-room cubic engine with bounded
adaptive diagnostics. Installer build 23 supports Glyphs 3.5 and Glyphs 4.

### Lean, understandable discovery

- `TOOL_CATALOG` is now the production source of truth for every active and
  removed command: name, title, concise description, category/tags,
  model/app visibility, effect, lifecycle/replacement, output schema, and all
  four MCP safety hints.
- One registration helper applies catalog metadata to FastMCP. Startup and
  tests fail on a missing catalog entry, duplicate registration, invalid
  schema, or attempted registration of a removed command.
- The raw registry contains 76 active tools. MCP Apps metadata exposes 65 to
  the model and reserves 11 feedback or host-UI wrappers for the app. Generated
  metadata for the model surface stays below 160 KiB.
- Eight commands are removed without aliases: `render_glyph_review_image`,
  `docs_enable_page_resources`, `measure_stem_ratio`,
  `review_collinear_handles`, both direct italic review/apply commands, and
  both direct compensated-tuning review/apply commands. Catalog tombstones
  document their replacements without registering them.
- The old profile selector, saved profile preference, startup filtering,
  aliases, and profile module are removed. Existing saved values are ignored.

### Structured workflow results

- All candidate-session tools, curve geometry/Reporter controls, four spacing
  tools, and kerning read/set/review/apply tools now return an additive
  `resultSchemaVersion: 1` structured envelope.
- The envelope normalizes mode, status, targets, summaries, warnings, errors,
  and workflow-specific data. Exact legacy JSON text remains available for
  existing clients.
- The existing MCP Apps feedback contract remains compatible while its
  visibility, annotations, descriptions, and schema attachment move into the
  catalog.

### Adaptive curve quality

- `review_curve_quality` defaults to `analysis_mode="adaptive"` and returns
  `geometryDataVersion: 2`. `sampled_v1` preserves reproducible 1.7 sampling.
- Bounded analysis adds parameterized extrema, inflections, stationary points
  and cusps, adaptive arc length, turning angle, self-intersections, G0/G1/G2
  joins, curve-to-line continuity, and declared-versus-geometric smoothness.
- Stable analytic roots are used where appropriate; bounded de Casteljau root
  isolation/subdivision and arc-length-aware sampling handle the remaining
  cases. Results remain measurements and conservative warnings, never an
  artistic score.
- `review_curve_quality_across_masters` compares compatible explicit masters
  and reports Tunni-ratio drift, normalized-curvature variation, event-count
  changes, continuity variation, path/shape indices, and stable topology
  incompatibility reasons.
- The native curve Reporter accepts `curvature`, `curve_events`, or both.
  Extrema, inflections, cusps, and continuity warnings are drawn with bounded
  markers; candidate and curve Reporters stay independent.

### Skills, tests, and compatibility

- Italic and outline guidance now routes batch work through candidate preview,
  session review, dry-run acceptance, explicit approval, and confirmed
  acceptance. Removed, app-only, misspelled, or unsafe routing references fail
  deterministic skill tests.
- The command table and count/category summaries are generated from the
  catalog; README keeps only the concise overview and link.
- Undefined Glyphs 4 master metrics now serialize as JSON `null` instead of
  leaking the Objective-C `2^63` sentinel value.
- Explicit kerning exceptions now resolve public glyph names to Glyphs' native
  glyph-ID keys in both host versions, while preserving `@MMK_*` class keys.
  This prevents shadow name-key pairs from being created in Glyphs 3.5.
- Analytic, metamorphic, adversarial, cross-master, Reporter, response-bound,
  registration, structured-result, and deterministic routing fixtures extend
  the suite. The combined Python feature suite passes 737 tests with 4
  intentional environment-dependent skips before final release gates.
- Mathematics remains standard-library based, local, deterministic, and
  clean-room with no ML, cloud service, native binary, or new dependency.

## 1.7.0 — Cleanroom cubic curve geometry

_August 10, 2026_

Glyphs MCP 1.7.0 adds independently implemented cubic Bezier review and
guarded handle balancing for Glyphs 3.5 and Glyphs 4. It introduces no model,
network service, native binary, or additional dependency.

Installer build 22 extends the same 1.7.0 candidate with a hybrid native
candidate-review workflow and grid-safe Tunni proposals. It supersedes and
invalidates every build-21 live QA result for final acceptance.

### Hybrid candidate review

- A second Reporter adds **View > Show Glyphs MCP Candidate**. It leaves the
  normal Glyphs outline unobscured and draws only the source/candidate
  symmetric difference: warm golden yellow for a current proposal and coral
  red with a `STALE` legend after a source edit. Candidate curvature remains a
  separate Reporter so visual decisions are not buried in overlay noise.
- The difference compositor now builds AppKit-native, topology-paired contour
  ribbons by tracing each source contour and its candidate in reverse and
  filling one `NSBezierPath`, following Glyphs' documented Reporter drawing
  pattern. Live Glyphs 4 inspection found that XOR, nested-clear groups, and a
  direct CoreGraphics fill could report successful drawing while emitting no
  visible pixels. The blend-free path retains `0.82` overlay alpha, changes no
  destination pixels outside the paired ribbons, and fails closed before
  drawing when display topology is incompatible.
- Typed preview tools cover Tunni balancing, collinear smoothing, italic first
  pass, and compensated tuning. They create bounded detached sessions and
  automatically enable the Reporter without dirtying or saving the font.
- Shared tools inspect/toggle sessions, optionally materialize complete native
  layer copies for normal Glyphs editing, re-review bounded manual deltas,
  accept a short-lived fingerprint-bound state, or discard only session-owned
  layers. Materialized manifests survive plug-in restart; ephemeral previews do
  not.
- Manual promotion is operation-specific. Topology, path/shape order,
  component identities and smart values, protected hints/guides/annotations,
  and unrelated metadata remain blocked. Successful acceptance removes
  candidate layers only after exact verification and preserves existing italic
  and compensated-tuning backup behavior.
- Rollback now repairs a Glyphs 4 identity edge case: reattaching a candidate
  layer can assign it a new layer ID. The layer metadata, process-local
  session, and persisted manifest are remapped together before rollback is
  reported successful, so a recovered candidate never points at a stale ID.
- Sessions are capped at 16 sessions, 256 entries, and 100,000 nodes. Oversized
  requests fail instead of truncating. Preview/review tools are Read-only;
  materialize/accept/discard remain Edit-only. No custom SelectTool is added.

### Grid-safe Tunni

- `review_tunni_geometry`, `apply_tunni_balance`, and candidate preview now
  default to `grid_policy="font"` using the ready-calculated
  `font.gridLength`; `continuous` remains explicit opt-in.
- `idealProposed` preserves continuous arithmetic. The authoritative
  `proposed` result comes from a deterministic bounded lattice search guarded
  by ray direction, movement, imbalance, on-grid, and `0.25` degree tangent
  limits. Integral grids return JSON integer coordinates and impossible cases
  return `no_safe_grid_candidate`.

### Curve engineering tools

- `review_tunni_geometry` reports intersections, endpoint handle ratios,
  relative imbalance, eligibility reasons, and conservative balance proposals
  for one explicit glyph/master/path target.
- `apply_tunni_balance` accepts only explicit curve end-node indices and
  requires exactly one of dry run or confirmation. Confirmed changes run on the
  main thread; target resolution, snapshot, recomputation, eligibility, writes,
  and read-back share one transaction. It requires a callable layer change
  batch, returns actual verified before/after coordinates, rolls back the
  complete path coordinate snapshot on failure, and never saves the font.
- `review_curve_quality` returns bounded sampled signed curvature, normalized
  metrics, inflection sign changes, degenerate tangents, exact maximum/median
  spike warnings with JSON-safe infinite-ratio markers, and smooth-join
  discontinuity warnings without claiming artistic approval.
- `render_glyph_review_image` accepts a `curvature` overlay with signed comb
  colors, a returned teal-positive/pink-negative sign legend, UPM-aware
  scaling, a `0.25em` length clamp, deterministic sampling reduction under a
  hard stroke budget, and explicit raw-path component omissions. This PNG
  curvature path is now a deprecated compatibility fallback.
- A native `GlyphsMCPCurvatureReporter` adds **View > Show Glyphs MCP
  Curvature**. It draws live signed comb teeth plus connected envelope runs in
  Edit View at `0.65` alpha. Native defaults are now 51 samples per cubic, a
  `0.010` scale, and a `0.12em` normal clamp with a `0.25em` hard guard.
  Curvature magnitude is placed along the path right normal, so correct Glyphs
  winding sends outer-contour combs outward and counter combs into counter
  space. Signed curvature still controls teal/pink colors and inflection
  behavior. Path direction participates in the bounded cache signature; the
  frame cap remains 2,000 teeth. The deprecated PNG keeps 51 samples, `0.02`,
  and `0.25em` while receiving the same outside-ink placement correction.
- `set_curve_review_overlay` toggles that Reporter through Glyphs' documented
  activation API, while `get_curve_review_overlay_state` returns availability,
  activation, last-draw counts, clamp/cap state, errors, and omitted components.
  Both tools are available in Read-only and Edit and never change or save a
  font.

### Cleanroom and compatibility boundary

- The geometry engine accepts plain node records and imports neither
  GlyphsApp nor AppKit/PyObjC. JSON review and visual rendering share the same
  formulas and fixtures.
- No SuperTool or SCGlyphsLib source is copied, translated, linked, or shipped.
  The contributor cleanroom record documents formulas, rejection limits,
  mutation safeguards, and deferred features.
- The Read-only profile exposes both review tools and both native curvature
  Reporter controls; Tunni mutation remains Edit-only. Tool schemas and path
  access cover Glyphs 3.5 paths and Glyphs 4 mixed shapes.
- Restricted profiles follow FastMCP's authoritative tool-manager registry,
  verify the exact enabled tool set before HTTP exposure, and abort startup
  rather than falling back to Edit tools when filtering cannot be proven.
- Numeric thresholds must be finite, explicit segment indices must be genuine
  integers, and the one-unit handle floor cannot be weakened by callers.
- Harmonization, callipers, path simplification, and ink coverage remain
  intentionally deferred pending separate specifications and validation.

### Server restart compatibility and verification

- A repeated Stop -> Start is refused while the prior Uvicorn thread is still
  alive. After it has fully stopped, Glyphs MCP clears the guarded
  `sse-starlette` 2.4.1 `AppStatus` shutdown flag and loop-bound event before
  constructing the HTTP app for the next server event loop. Missing or changed
  `AppStatus` layouts are tolerated without blocking startup.
- An adversarial surface contract fixes the intentional budget at `83`
  decorated tools: `81` protocol-visible and `2` app-only. It requires unique,
  bounded descriptions, preserves snake_case except for the legacy
  `ExportDesignspaceAndUFO` name, and proves the Read-only allowlist contains no
  font mutation, execution, save, or file-writing tool. The three compensated-
  tuning commands now expose concise descriptions, and packaged skills use only
  the current Read-only/Edit profile language.
- The build-22 local gate passes `723` Python tests with `4` intentional
  environment-dependent skips, all `104` Xcode installer tests, the unsigned
  Debug installer build, documentation/skill validation, source/Plugin Manager
  parity, schema/profile coverage, and release-security metadata checks. The
  corrected candidate module passes the complete HCR1-HCR8 matrix in both
  Glyphs 4 and Glyphs 3.5.
- A final Glyphs 4 restart loaded runtime `1.7.0+70b5bcb204b1`. Its
  authoritative live tool registry contained all `83` registered entries with
  zero blank descriptions, including the three compensated-tuning commands.
  The already-open Codex task retained its pre-reconnect catalog text, so
  clients still need to reconnect after a plug-in restart to refresh
  `tools/list` descriptions.
- On August 10, the corrected candidate module was reloaded from the canonical
  checkout into Glyphs 4.0 / Python 3.14.6 and exercised on a serialized
  `/private/tmp` Gee gee copy. Stale-source, topology, unrelated-node, permitted
  manual-edit, changed-after-review, and consumed-token checks all failed or
  passed as specified. Injected write, read-back, `endChanges`, and manifest
  cleanup failures each restored the source, candidate, and manifest. Glyphs 4
  assigned a new layer ID during cleanup rollback; the repaired manifest
  followed it and the session immediately re-reviewed as ready. Reloading the
  process-local state removed an ephemeral session while recovering the
  materialized one from font/layer metadata; guarded discard then removed only
  that candidate. The copy closed without save and retained its exact 412-file
  hash `64bb9cdd82049885cb04cf09646d3a94d05e464c867357d0c4a7d93cb1396c11`.
- On August 10, Glyphs 3.5 build 3530 / Python 3.12.3 loaded runtime
  `1.7.0+ef4b95f03e4d` and completed the same adversarial candidate matrix on a
  serialized 37-file SDK v3 fixture. Stale source, topology, unrelated-node,
  permitted manual-edit, changed-after-review, and consumed-token cases all
  behaved as specified. Injected write, read-back, `endChanges`, and manifest
  cleanup failures restored complete state; cleanup rollback reassigned the
  materialized layer from `0A16CF95-28A0-4F5C-90A6-3C54A2FEC703` to
  `C1A668C5-CD99-4E8E-AC0F-4B830C82469C`, and the repaired manifest followed
  that new ID. Reloading process-local state discarded an ephemeral-only
  session while recovering the materialized session from metadata; guarded
  discard removed only its owned layer. The fixture closed without save and
  retained its exact tree hash
  `b98c3e2aaa7f916a4c7fc7cc467a75a9ba1ad154f631da6ea85cc966a2284fd9`
  and font hash
  `86ba946d125a404e6bb9ccce992b832c93f81bf16edf5895969ac615acd5baa8`.
- A final restarted Glyphs 4.0 / Python 3.14.6 pass loaded runtime
  `1.7.0+dc567a3732de` and proved that the AppKit-native difference compositor
  emits real localized pixels. An overlay-off/on comparison of Gee gee `G` at
  the same 650-point viewport found 2,450 changed canvas pixels, including 511
  yellow-shifted pixels, while the Reporter reported one changed path, 12
  changed nodes, `8.27806` units maximum sampled outline displacement, and no
  drawing error. The user reviewed and explicitly approved that proposal;
  token-bound dry-run and confirmed acceptance then changed exactly the 12
  reported off-curve handles, verified the read-back, removed the ephemeral
  session, and reported `fontSaved:false`. The source document is intentionally
  left changed in memory for the user to save or discard; Glyphs MCP did not
  save it.
- Live Glyphs 4.0 with Python 3.14.6 and runtime
  `1.7.0+531bbc42f912` passed the all-master candidate preview, native
  materialization, cosmetic rename plus one permitted manual edit, bounded
  re-review, dry-run, confirmed promotion, overlay-only promotion, consumed
  token rejection, metadata recovery after process-local state loss, and
  owned-layer discard on a serialized `/private/tmp` copy of Gee gee. Five
  source masters matched their complete expected post-acceptance snapshots;
  candidate layers, manifests, backups, and ephemeral state were empty after
  cleanup. The copy was closed with changes discarded, its 412-file tree hash
  remained `a4fe531545c7ffb75fd686e94d23dbc687d1e7cd93ebc740904869ee1cbc76b2`,
  and no font was saved.
- A final restarted Glyphs 3.5 / Python 3.12.3 pass loaded runtime
  `1.7.0+dc567a3732de` and visually confirmed both native Reporters on Inter
  `G`, Regular. The candidate compositor emitted one localized golden ribbon
  group for four eligible Tunni segments; an overlay-off/on capture at the same
  650-point viewport found 19,171 changed pixels in the glyph crop, including
  1,350 clearly yellow-shifted pixels. The separate curvature Reporter drew
  408 bounded teeth across eight cubics: the teal outer comb pointed outside
  the shape and the pink inner comb pointed into the white counter, with no
  clamp, cap, degenerate sample, warning, or drawing error. Candidate review
  and acceptance dry-run passed without changing or saving the already-edited
  source document.
- That live pass found and fixed a fail-closed integer/float representation
  mismatch: the grid engine intentionally serializes integral coordinates as
  JSON integers while Glyphs reads the same `NSPoint` values back as floats.
  Review-token fingerprints remain strict; recomputation and write-back now
  compare complete snapshots geometrically. The regression covers an
  unchanged materialized candidate and rejects any real coordinate change.
- Live Glyphs 3.5 build 3530 with Python 3.12.3 and the same fixed runtime
  `1.7.0+531bbc42f912` passed a native all-master Reporter preview and a guarded
  materialize, re-review, dry-run, and confirmed acceptance on Inter glyph
  `a`. Five masters produced eligible grid-safe proposals and followed active
  master switching; the Display master was correctly excluded because its
  imbalance was already below threshold. Acceptance changed exactly the two
  targeted Thin-master handles, matched the complete expected layer snapshot,
  removed the candidate layer and manifest, and created no backup.
- The Glyphs 3.5 mutation ran only on a serialized `/private/tmp` package copy.
  It passed the fixed integer/float semantic comparison, was closed with
  changes discarded, retained its exact 3022-file tree hash
  `8da828278bf638edb0e47dfd8e6bb0ca399e30aa51f3649dffd8b3e6ba60ef58`,
  and was deleted. The user's original Inter document received read-only
  Reporter previews only; its exact source fingerprint, handles, manifest,
  and on-disk tree remained unchanged. It was already document-edited before
  QA, so it was left open and never saved by the test.
- Live Glyphs 3.5 build 3530 with Python 3.12.3 and runtime
  `1.7.0+dc6234a3dc21` passed CG1-CG6 on an untitled path-only disposable
  font. The pass verified Tunni ratios and rejection reasons, signed curvature,
  a real AppKit PNG comb, exact dry-run immutability, two-handle confirmed
  writes with stale-state recomputation, and complete rollback for controlled
  write, read-back, and `endChanges()` failures.
- Profile restarts exposed exactly `29` Read-only tools and `71` Edit tools;
  mutation and code execution were unavailable in Read-only. The active-thread
  restart guard followed its expected wait path, and a subsequent restart after
  full shutdown initialized successfully.
- The Glyphs 3.5 pass used two open cubic paths and no components. Component
  omission and mixed-shape ordering remain covered by automated tests and the
  live Glyphs 4 pass. Synthetic mixed-component and visible serialized
  temporary fixtures exposed Glyphs 3.5 host alignment and autosave hazards;
  all temporary artifacts were removed, the disposable font was closed without
  saving, and the user's remaining font stayed unedited.

## 1.6.0 — Verified update staging and safer spacing workflows

_August 6, 2026_

Glyphs MCP 1.6.0 adds opt-in, fail-closed update discovery and staging while
making automatic spacing substantially safer for capitals, figures, tabular
fonts, negative sidebearings, and low-confidence punctuation. It also refreshes
the bundled italic workflow with Unicode-aware symbol review guidance.

### Easier future updates

- Background checks use GitHub's stable latest-release metadata, derive the
  exact tag page locally, stay bounded and non-modal, and can be disabled.
- The installer offers a plain-language **Make future updates easier** option
  separately for Glyphs 3 and Glyphs 4. Opting in installs a fixed,
  Developer ID-signed helper
  with hardened runtime, timestamp, ownership, permission, team, and protocol
  checks.
- The server window presents available versions in a discreet positive banner
  with a simple message and an aligned action. Signing and verification details
  remain in the release documentation instead of the main status message.
- Release discovery never downloads or changes the installed plug-in. A user
  must click **Prepare Update** before the helper may fetch the exact versioned
  installer and checksum assets.
- Preparation verifies checksums, archive structure, version, Developer ID,
  notarization, and the staged plug-in receipt. The running and installed
  plug-ins remain untouched; 1.6.0 deliberately stages a verified candidate
  rather than silently activating it.
- Version 1.5.4 cannot bootstrap this new helper. Existing users install 1.6.0
  with its signed installer; 1.6.0 can then prepare later stable releases and
  direct the user to their signed installer for activation.
- Cancellation, offline failure, malformed metadata, hostile URLs, bad
  signatures, wrong versions, and unowned updater data fail closed without
  interrupting the MCP server.
- Automatic client reconnection no longer leaves the server window showing a
  false red HTTP 404 when a pre-restart session is rejected and cleaned up.
  Expected transport retries remain available in the debug log, while genuine
  MCP request failures still appear in the activity status.

### Class-aware spacing safeguards

- Automatic references now resolve by glyph class: uppercase letters use `H`,
  lowercase letters use the lowercase strategy, and decimal figures use `one`.
  Explicit `x`, `H`, `one`, `*`, and arbitrary available glyph references keep
  their prior meaning.
- Review and apply results report glyph classification, requested and resolved
  references, deterministic fallbacks, current/proposed metrics, normalized
  changes, confidence, tabular evidence, and structured issues.
- Optional em-normalized guards warn below `-0.05em` and block ordinary upright
  base glyphs below `-0.10em` by default. Geometry-supported overhangs, marks,
  italics, allow lists, and named user overrides remain explicit and auditable;
  negative values are never silently changed to zero.
- Mutating apply refuses blocked or manual-review results unless the glyph is
  named in the matching override list. Review and dry-run apply share the same
  assessments, and no spacing operation saves a document automatically.
- Automatic tabular preservation now requires fixed-pitch metadata, equal
  default-figure widths, metrics relationships, or explicit mode. Narrow
  punctuation is treated as lower-confidence visual-review work.

### Optional multi-host agent plugins

- One shared versioned package now provides native manifests and repository
  marketplace catalogs for Codex/ChatGPT, Claude Code, Cursor, and GitHub
  Copilot CLI.
- Every host manifest is aligned to Glyphs MCP `1.6.0` and loads the same nine
  packaged skills and localhost MCP connection. Skills inherit the package
  version, while the server continues to report the native plug-in version.
- Agent plugins remain host-owned and optional. The native installers do not
  add or remove them, and repo-local skills, global standalone skills, and
  manual MCP configuration remain supported.
- GitHub Copilot CLI supports both the repository marketplace and direct
  subdirectory installation. The repository does not opt Copilot cloud agents
  in automatically through `.github/copilot/settings.json`.

### Bundled skills and guidance

- New `glyphs-mcp-release` skill separates local candidate preparation, signed
  artifact production, verified upload, and public publication, with linked
  commands and explicit authorization gates for every external release action.
- `glyphs-mcp-spacing` now documents the complete guarded review, comparison,
  proofing, dry-run, override, verification, and no-save workflow, with a linked
  negative-sidebearing reference.
- `glyphs-mcp-italic-first-pass` now surfaces Unicode-aware review tiers for
  symbols that may remain upright. These tiers are advisories only and never
  silently exclude or transform glyphs.
- Canonical skills, the shared multi-host package, runtime mirrors, prompts,
  documentation, and release-gate coverage are synchronized.
- The release-version helper updates all four agent-plugin manifests and
  supports a non-mutating dry run while retaining support for current generic
  server-version wording and older FastMCP-specific README wording.
- Multi-word documentation searches fall back to ranked individual terms only
  when the complete phrase has no match, so class-and-member queries such as
  `GSLayer bounds` resolve to the bundled API reference.

## 1.5.4 — Installer ABI diagnostics

_July 31, 2026_

Glyphs MCP 1.5.4 prevents both supported installers from reporting success when
Glyphs' active Python cannot import existing native dependencies. It addresses
the Python 3.14 / `cpython-311` failure reported in issue #47 without changing
or removing shared packages.

### Detection before changes

- Both installers run the same pure-standard-library JSON probe with the exact
  Python selected for each Glyphs 3 or Glyphs 4 target.
- The target's `Scripts/site-packages` is explicitly prioritized while checking
  the complete runtime import set, including `pydantic_core`, `objc`,
  `_cffi_backend`, and `rpds`.
- Missing packages and pure-Python modules remain non-blocking before
  dependency installation. Existing broken imports, incompatible CPython tags,
  and incompatible Mach-O architectures block installation.
- Compatible CPython extensions, `.abi3` modules, universal binaries, and mixed
  directories with a successfully imported compatible candidate are accepted.
- Every selected target passes preflight before pip, plug-in replacement, or
  client configuration starts. Errors identify the interpreter and offending
  files and remain available as structured JSON in the log.

### Strict verification, limited scope

- Post-install verification now uses the shared probe instead of duplicated
  inline import snippets. Missing imports, nonzero exits, malformed output,
  unexpected origins, timeouts, and stderr-only failures prevent completion.
- Interactive and non-interactive terminal installs use the same checks and
  retain exit code `2` for incompatible or unverifiable runtimes.
- This release does not delete, back up, reinstall, or isolate shared packages.
  Dependency isolation and automated repair remain a later milestone pending
  feedback from the Glyphs team.
- Signed-bundle bytecode-cache handling remains a separate packaging task and
  is not changed by this diagnostic patch.

## 1.5.3 — Verified server readiness and startup diagnostics

_July 29, 2026_

Glyphs MCP 1.5.3 closes the diagnostic gap where a live server thread could be
reported as running before Uvicorn had completed startup and bound its socket.

### Server readiness

- The server panel stays in **Starting** until pinned Uvicorn 0.35 confirms
  readiness; only then does it report **Running** or emit success output.
- Server-thread exceptions and exits are classified as startup failures,
  unexpected exits, or intentional stops.
- Failures persist as a red **Error** with the affected port and retry
  guidance. Full diagnostics go through `GeneralPlugin.logError` to Glyphs’
  Macro Panel, with `print` as a fallback.
- Manual startup failures retain the alert, while auto-start failures remain
  non-modal. Recovery stays user-controlled with no automatic retry loop.
- The localhost endpoint and MCP protocol are unchanged.

## 1.5.2 — Ownership-safe skills and atomic parameter edits

_July 29, 2026_

Glyphs MCP 1.5.2 closes two safety gaps found in the 1.4.0 review while
preserving the signed 1.5 release path and deterministic Balanced workflow.

### Safety fixes

- Global Codex and Claude Code skill installs now write a repository-owned
  marker into every copied skill directory.
- Skill overwrite and uninstall operations require that exact marker and skill
  name. An unrelated or older unmarked same-name directory is preserved and
  reported instead of being removed.
- Confirmed `set_custom_parameters` batches now snapshot each targeted
  parameter's existence, exact value, and active state before mutation.
- Every assignment and deletion is verified. A failed write, read-back, or
  redraw restores and verifies the complete batch and reports structured
  rollback status without saving the font.

### Upgrade note

Skill directories installed before ownership markers were introduced are
deliberately treated as unverified. Move or remove a confirmed older Glyphs MCP
skill directory once before reinstalling; the new installation will carry the
marker used by future updates and uninstall operations.

## 1.5.1 — Signed release provenance and corrected plug-in delivery

_July 29, 2026_

Glyphs MCP 1.5.1 republishes the 1.5 feature line from a GPG-signed annotated
tag and carries the deterministic Balanced workflow through the hardened
release path introduced in 1.5.0.

### Release integrity

- The exact `.glyphsPlugin` payload is signed with Developer ID, submitted to
  Apple independently, stapled, and then stored unchanged in the notarized
  installer.
- macOS-app and terminal Copy installations preserve the payload bytes, CDHash,
  and Team ID. Any mismatch fails transactionally instead of ad-hoc re-signing
  the installed plug-in.
- The installer app, DMGs, checksum manifest, embedded payload, and a simulated
  installed copy must all pass signature, timestamp, notarization, Gatekeeper,
  version, and checksum gates before publication.
- The source release is identified by a GPG-signed Git tag registered to
  Thierry Charbonnel's verified GitHub email. This Git signature is separate
  from Apple Developer ID signing and notarization.

### Confirmed 1.4.1 issue

The final plug-in installed by 1.4.1 can carry an ad-hoc signature, no Developer
Team ID, and a quarantine attribute. macOS may consequently block it when
Glyphs starts even though the outer installer was notarized. Users should
upgrade through the signed installer and should not bypass Gatekeeper or remove
quarantine manually.

The experimental Balanced italicification behavior and compatibility defaults
remain those documented for 1.5.0.

## 1.5.0 — Experimental italic first passes for design exploration

_July 29, 2026_

Glyphs MCP 1.5.0 introduces Balanced italicification as an opt-in candidate
inside an explicitly experimental first-pass workflow. Its purpose is to help
a designer construct a useful emphasis companion to a Roman—not to generate
or replace a finished italic design. The expanded validation ranks Balanced
best for deterministic path geometry and promotes it as the recommended
experimental mode. Existing calls still default to Cursivy.

### The highlights

- **A reproducible mechanical starting point.** Balanced no longer depends on
  the installed Glyphs Transformations filter. It builds Raw, applies the
  pure-Python conservative correction at partial strength, interpolates those
  coordinates, then applies the requested final straight-stem compensation
  without changing topology or curve handles.
- **Design work remains visible.** Review reports anchors, components, bounds,
  metrics, topology, stem measurements, filter failures, and blocked component
  masters before any confirmed apply. Optical form, rhythm, spacing, kerning,
  alternates, and proofing remain manual design decisions.
- **Three-family Broad-Latin evidence.** A fixed 543-glyph manifest covers
  Basic Latin, Latin-1, Latin Extended, punctuation, currency, letterlike
  symbols, and number forms in pinned Inter and Noto Sans sources; pinned IBM
  Plex Sans contributes 391 Roman/Italic shared values.
- **Balanced passes the promotion gates.** All 543 Inter, 543 Noto Sans, and
  391 Plex glyphs preserved topology and source data. The test accepted 135,
  102, and 102 stem pairs respectively, with effectively zero source-width
  error after compensation. Recursive construction analysis identified and
  blocked 23 Inter and 2 Noto Sans glyphs whose component transforms do not
  commute with local shear, including Inter's reflected `d` and `q`. No unsafe
  component construction was applied.
- **High-resolution visual evidence.** Paginated 144-DPI contact and
  silhouette-difference sheets compare Roman, Raw, deterministic Partial,
  deterministic Balanced, and each family's official italic. A combined
  `4800 × 6424` story sheet shows both capacity and design limits. Official
  italics remain qualitative references, not numeric targets.

### Compatibility

- Existing calls that omit `slant_mode` continue to use Cursivy.
- Balanced remains opt-in and is the recommended experimental option, with
  `curve_strength=0.75` and `stem_compensation=1.0`. The controls are
  independent; full final compensation can make the partial interpolation
  visually subtle on accepted stems.
- Review is a genuine detached-layer dry run, confirmed apply never saves the
  font, and Raw/Cursivy behavior remains compatible with previous releases.

### Installation integrity

- The macOS installer now preserves the embedded plug-in's Developer ID
  signature instead of replacing it with an ad-hoc signature. Source, staged,
  and installed bundles must have the same CDHash and Team ID, or installation
  is rolled back.
- Terminal **Copy** mode downloads the installer ZIP for the checkout's exact
  published version and verifies its SHA-256 manifest, Developer ID identity,
  notarization ticket, Gatekeeper acceptance, version, and embedded plug-in
  signature before installing it transactionally.
- The installer's update check and update payload now resolve the latest
  non-draft, non-prerelease GitHub release. Mutable `main` source archives are
  no longer used as an update channel.
- Source-link mode remains available for trusted development checkouts, but is
  explicitly outside the signed-release and notarization guarantee.
- Public release assets no longer include the unsigned standalone plug-in ZIP.
  The release verifier simulates the final installed copy and requires its
  executable bytes and Developer ID signature to remain unchanged.
- Signed plug-in and skill payloads are stored in the installer as an immutable
  compressed-tar resource. The release build verifies its checksum and every
  extracted code signature again after signing the outer app.
- The exact archived plug-in is notarized independently before the outer app,
  and its Apple ticket is stapled into the custom `.glyphsPlugin` bundle before
  the outer app is re-signed and notarized. Both installer paths validate that
  ticket before copying the plug-in.

Read the
[experimental italic guide](content/italic-first-pass.md) and the
[Broad-Latin benchmark](content/contributor/italic-balanced-broad-latin-benchmark.md).

## 1.4.1 — Faster, bounded installer dependency setup

_July 28, 2026_

**Known issue:** the final installed plug-in can be ad-hoc signed and retain a
quarantine attribute, causing macOS to block it when Glyphs starts. Upgrade to
1.5.1 or later; do not bypass Gatekeeper or remove quarantine manually.

Glyphs MCP 1.4.1 makes repeated installer runs substantially smaller and more
predictable, especially with Glyphs 4 and Python 3.14.

### The highlights

- **Only the required PyObjC bindings.** The installer now installs
  `pyobjc-core` and `pyobjc-framework-Cocoa`, which provide the Objective-C
  runtime, Foundation, and AppKit used by Glyphs MCP, instead of every macOS
  framework binding.
- **Healthy dependencies are reused.** Before invoking pip, the installer
  compares every pinned requirement and verifies the runtime imports. When the
  installed environment is current, dependency installation is skipped.
- **Bounded waits and useful failures.** Dependency commands have an overall
  timeout, while pip uses bounded network timeouts and retries. Cancellation
  terminates the running command cleanly.
- **Visible Wizard progress.** The Wizard and advanced Install view show the
  current resolution, download, installation, or verification activity instead
  of leaving package details only in the Status log.
- **Consistent helper installers.** Terminal and shell installation paths no
  longer upgrade pip or request forced package reinstalls.

### Verification

- The complete local release gate passes with `401` Python tests and `82`
  macOS installer tests, followed by a successful unsigned Debug build.
- A disposable Python 3.14 environment imports `objc`, `Foundation`, `AppKit`,
  MCP, and FastMCP with `75` installed distributions, including only `2`
  PyObjC distributions. The previous full PyObjC dependency path installed
  `232` distributions, including `159` PyObjC distributions.
- The dependency preflight recognizes the completed environment and skips pip
  on the next installer run.

## 1.4.0 — A reliable plug-in UI and portable skill workflow

_July 27, 2026_

Glyphs MCP 1.4.0 expands the repository plug-in into a consistent workflow for
ChatGPT, Codex, Claude, and Cursor. It repairs embedded feedback actions,
refreshes the UI for current ChatGPT light and dark surfaces, adds guarded
authoring tools, and grows the synchronized skill bundle to eight workflows.

### The highlights

- **Feedback actions now reach the host.** OpenType Features, Refresh, and
  reviewed actions detect the host's server-tool capability, use the compatible
  OpenAI bridge when needed, and surface recoverable failures instead of
  appearing to do nothing.
- **A ChatGPT-aligned review panel.** Updated colors, type sizes, whitespace,
  focus states, action hierarchy, and responsive layouts work across light,
  dark, and narrow embedded surfaces.
- **Eight portable skills.** The canonical skill sources and packaged plug-in
  mirrors now cover connection, spacing, kerning, OpenType features, outlines
  and documentation, italic first passes, icon-font Unicode workflows, and
  Glyphs plug-in development.
- **More guarded font operations.** New tools support previewable custom
  parameters and Unicode assignment while preserving the existing confirmation
  and no-automatic-save boundaries.
- **Cross-client setup guidance.** New documentation covers the embedded
  Codex/ChatGPT UI, Claude Code and standard Claude MCP connections, and Cursor
  through `.agents/skills`, optional `.cursor/skills`, and
  `.cursor/mcp.json`.
- **Structured and text fallbacks remain first-class.** Claude, Cursor, and
  other MCP clients can use the same tools and skills even when their host does
  not render the embedded OpenAI UI.

### Verification

- The complete Python suite, Xcode installer tests, unsigned Debug installer
  build, documentation build, source/package synchronization checks, and local
  release checks cover this release.
- Browser fixtures exercise light, dark, and narrow layouts.
- Host-bridge fixtures verify successful OpenType Features and Refresh calls as
  well as recoverable unavailable and failure states.

### Remaining live QA

Live Glyphs 3.5 and Glyphs 4 compatibility checks remain a separate manual
validation step before publishing signed and notarized installer assets. This
tag does not create a GitHub Release or publish packages.

## 1.3.0 — Glyphs 4, safely—and a better Codex workflow

_July 19, 2026_

Glyphs MCP now understands the new Glyphs 4 file-format model while continuing
to work with Glyphs 3.5. It also introduces a first-class Codex marketplace
plug-in and an embedded review panel. This release is designed around one
promise: AI-assisted font work should be powerful, visible, and safe.

### The highlights

- **A first-class Codex experience.** Install the repository marketplace
  plug-in to connect Codex to Glyphs MCP, load six focused typography skills,
  and use an embedded feedback panel without duplicating global MCP setup.
- **Review before you apply.** The new panel presents server, font, glyph, and
  OpenType reports alongside guarded spacing, kerning, and handle-smoothing
  previews. Short-lived plans are revalidated before explicit confirmation;
  none of these workflows saves the font.
- **Advanced outline data stays attached.** Path edits preserve mixed shape
  order, shape groups, locked state, styling, colors, gradients, user data,
  higher-order interpolation metadata, and properties introduced by Glyphs 4.
- **Safer path round-tripping.** `get_glyph_paths` now returns
  `pathDataVersion: 2`, including shape positions and the raw node information
  needed to distinguish newer node types. Existing version-1 payloads are still
  accepted.
- **Atomic edits with a safety net.** Compatible coordinate edits happen in
  place. Topology changes clone existing paths and nodes, retain surrounding
  components and images, and restore the original layer if writing or
  verification fails.
- **Your file format is visible—and respected.** Font summaries report
  `formatVersion` and `lastSavedAppVersion`. Saving reports the format before
  and after the operation and never requests a conversion.
- **Official Glyphs 4 documentation is built in.** Documentation search now
  includes the official ObjectWrapper reference, version 3 and 4 file-format
  specifications, and the regular `.glyphs` and `fontinfo.plist` schemas.
  Results identify their source type, format version, and official URL.
- **Richer inspection for modern Glyphs files.** Path, glyph, and component
  reports now include shape-type counts, non-path shapes, group and attribute
  diagnostics, component `traverseAnchors`, raw node metadata, and focused
  compatibility warnings.
- **A hardened release pipeline.** Local publishing now fails closed around
  tests, signed tags, remote commit alignment, Developer ID signatures,
  notarization, Gatekeeper acceptance, exact release assets, and SHA-256
  checksums.

### Designed for compatibility

- Existing tool names and required arguments are unchanged.
- Legacy `get_glyph_paths` output remains valid input to `set_glyph_paths`.
- Glyphs 3.5 and Glyphs 4 are supported by the same plug-in bundle.
- Non-UI MCP clients receive the same feedback-tool information as text and
  structured output.
- Version-3 documents remain version 3 unless Glyphs itself upgrades them for a
  version-4-only feature.
- Unsafe rewrites involving node types that cannot be round-tripped are rejected
  before the layer is changed.

### Under the hood

- The bundled SDK reference now comes from the
  [official GlyphsSDK repository](https://github.com/schriftgestalt/GlyphsSDK),
  pinned to the documented Glyphs 4 revision.
- The documentation generator now lives in this repository, making reference
  builds reproducible without a private SDK fork.
- The source and Plugin Manager bundles share the same regenerated documentation
  and code.
- Codex marketplace skills are synchronized from the repository's canonical
  skill sources.
- The release is covered by metadata-preservation, rollback, schema, search,
  feedback-panel, marketplace, bundle-sync, installer, and Glyphs 3.5/4
  compatibility tests.

### Intentional scope

Version 1.3.0 adds safe compatibility, not direct authoring for every new Glyphs
4 feature. Dedicated controls for gradients, palettes, shape groups, contextual
kerning, smart-glyph axes, and higher-order interpolation remain planned for
future releases. Glyphs remains responsible for file-format conversion.

Learn more in the
[Glyphs 4 announcement](https://forum.glyphsapp.com/t/glyphs-file-format-documentation-version-4/36742)
and the
[official version 4 specification](https://github.com/schriftgestalt/GlyphsSDK/blob/Glyphs4/GlyphsFileFormat/GlyphsFileFormatv4.md).
