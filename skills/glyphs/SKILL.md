---
name: glyphs
description: Route Glyphs 4 font work to the lean MCP tools and independent companion plugins.
metadata:
  surface: glyphs-mcp-v2
---

# Glyphs Font Workflows

For compiled TTF comparisons, load [font comparison](references/font-comparison.md).
This file-based workflow needs the sidecar and optional Diffenator runtime,
without a live Glyphs document or saved-font baseline.

For creating, revising or debugging a Glyphs 4 script/plugin, use
[$glyphs-mcp-development](../glyphs-mcp-development/SKILL.md). Offline coding
needs no connection, document discovery or Save. Generic Python with no Glyphs
app or font target needs no Glyphs skill.
OpenType source work uses [the native feature skill](../glyphs-mcp-opentype-features/SKILL.md).

To open an existing native font file, use [font opening](references/font-opening.md).
This needs no existing document, saved baseline or script and never saves.
For UFO/OTF/TTF import, activation, Edit-tab opening or closing, use
[document lifecycle](references/document-lifecycle.md). Close requires explicit
save/discard handling and resolves no pending jobs.

## Optional workflows

- For Alternate layers, export-specific glyph swaps or axis-conditional shape changes, use [Glyphs Switching Shapes](../glyphs-mcp-switching-shapes/SKILL.md).
- To derive Latin small or petite capitals from uppercase with a reviewed pilot, use [Small and Petite Caps](../glyphs-mcp-small-caps/SKILL.md).

- For structural path diagnosis and profile-preserving seam repair, use [Path Doctor](../glyphs-mcp-path-doctor/SKILL.md).

- For explicit Spacecraft 2 spacing or kerning, use [Glyphs Spacecraft](../glyphs-mcp-spacecraft/SKILL.md).
- For spacing, respacing, sidebearings or widths, use [Glyphs Spacing](../glyphs-mcp-spacing/SKILL.md). Applying existing metrics keys is a separate native command from computing reference-based suggestions.
- For hinting stems, alignment zones, manual or automatic hints and small-size rendering, use [Glyphs Hinting](../glyphs-mcp-hinting/SKILL.md).
- For interpolation-kink detection or HOI repair, use **Glyphs Dekink** (`$dekink-native`) when installed. See the [optional skill catalog](https://github.com/thierryc/glyphs-mcp-skills).
- For image-to-outline tracing or matching a reference master, use **Glyphs Beztrace Tracing** (`$beztrace-vectorize-image`) or **Glyphs Beztrace Matching** (`$beztrace-match-masters`). See the [Beztrace skill sources](https://github.com/thierryc/beztrace/tree/main/skills).
- For outline-to-stroke handwriting authoring, use **Glyphs PlotFont Strokes** (`$plotfont-stroke-authoring`) when its research dependencies are available.

Optional instructions do not imply an installed engine, native companion or MCP
capability. If a skill is unavailable, explain the missing requirement and use
the app catalog or its source link for setup; do not invent tools or a fallback.

## Continue from known context

To create a new font, use [font creation](references/font-creation.md). No
existing document or saved baseline is required; creation itself never saves.

Reuse the verified catalog, identity and capabilities of the **specific MCP
connection**, plus the intended font's `document_id`. A follow-up or switch to a
focused skill does not restart setup. If the connection is unverified or changed,
load [connection setup](references/connection-session.md); it distinguishes lean
v2, v1 and mismatches. Check a workflow's required `readCapabilities`/`jobKinds`
against that retained `get_status` response. Refresh it after a component update, known process
restart, changed endpoint, contradictory evidence or a request for current health.
Missing private capabilities mean the installation needs updating: update the
bridge, sidecar and skills together. Do not maintain fallback workflows.

At initial `get_status`, inspect health as well as capabilities. Follow automatic
health advisories in tool responses; do not check status before every action.
Refresh health after a resource refusal or before substantial work after a pause
longer than five minutes. Respect retry timing, retain request identities, reuse
open fonts, process files sequentially under pressure, and avoid unnecessary new
tabs. Health freshness is independent of session-scoped capability validity.
See [Glyphs Health](references/health.md) for deferral and recovery semantics.

Call `list_documents` only when the intended document has no valid retained ID,
after `document_not_found` or a known bridge/Glyphs restart, or to resolve an
explicit target change. Never silently substitute another open font. A missing
glyph is not a discovery trigger. “Current/frontmost font” may require fresh
intent resolution; see [document targeting](references/document-targeting.md).
Each `read_entities` call reads fresh contents. Dirty fonts need no Save for reads.

Tool descriptions provide compact routing and critical boundaries. Use the
linked operation reference for full schemas, examples and limits; never treat an
omitted detail in the catalog as new permission or an increased limit.

Load only the reference needed for the requested operation. Reuse instructions
and cited excerpts already in context; fetch only a missing or changed section.
A focused skill inherits this connection/document context without reloading this
entry. Resolve genuine context gaps; do not treat remembered font data as current.

| Requested work | Focused reference |
|---|---|
| Discover glyph names | [Glyph discovery](references/glyph-discovery.md), requiring `glyphs.list.v1` |
| Glyph metadata | [Metadata](references/metadata-reads.md) |
| Font View sidebar categories, Smart/List Filters or “Invalid filter in sidebar” | [Sidebar filters and predicate syntax](references/sidebar-filters.md) |
| Read or set glyph color tags, including orange review markers | [Glyph colors](references/glyph-colors.md), requiring `native.action.v1` and `set_glyph_color` for edits |
| Dimensions palette reference notes: read/fill freely, approve overwrites in conversation | [Dimensions](references/dimensions.md) |
| Native master IDs, metrics, axis positions or italic angle | [Masters](references/master-reads.md) |
| Discover a glyph's exact layer IDs and native types | [Layer discovery](references/layer-discovery.md), requiring `layers.list.v1` |
| Exact layers, fractional metrics and bounds | [Layers](references/layer-reads.md) |
| Current master or selected glyphs in Font/Edit View | [Context](references/context-reads.md), requiring `document.context.v1` |
| Active layer, selected-object counts or optional node details | [Selection](references/selection-reads.md), requiring `selection.context.v1` |
| Discover kerning groups or stored pairs | [Kerning discovery](references/kerning-discovery.md) |
| Exact stored kerning | [Kerning reads](references/kerning-reads.md) |
| Set/remove exact glyph or group kerning entries | [Typed kerning edits](references/kerning-edits.md), requiring `kerning.edit.exact.v1` |
| Language-filtered pairs and proof strings to inspect | [Kerning proofing](references/kerning-proofing.md), requiring `kerning.proof.v1` |
| Additive advance changes | [Widths](references/width-changes.md) |
| Glyphs-native metrics, outline/component/background, glyph-info or automatic-feature commands | [Closed native actions](references/native-actions.md), requiring `native.action.v1` and the action in `nativeActions` |
| Feature source discovery and saved/live compiler diagnostics | [Feature compilation](references/feature-compilation.md), requiring `features.read.v1` and a compile capability |
| Static, variable, WOFF/WOFF2 export and bounded shaping checks | [Font export](references/font-export.md), requiring `instances.read.v1` and export/verification capabilities |
| Color, icon/Unicode, production or LitSquare audit scope beyond these jobs | [Specialized scope](references/specialized-scope.md) |
| Direct native bulk edits or custom font-level changes | [Python script jobs](references/python-scripts.md), requiring `script.native.v1` and `script.recovery.snapshot.v1` |
| Local Git checkpoints, action history, comparison or historical restore | [Git checkpoints](references/git-checkpoints.md), requiring `font.checkpoints.v1` |
| Connection failure | [Troubleshooting](references/connection-troubleshooting.md) |
| Glyphs crashed or unexpectedly exited | [Crash recovery](references/crash-recovery.md); ask before any temporary autosave pause |

Use the matching spacing, kerning, italic-first-pass, master-compatibility or
outlines skill only when its domain is needed. Curve Inspector and Reference
Inspector are independent companions. Use development or scripting for a
separately authorised native operation, release for packaging, and
maintainer-feedback for a reproducible defect. Ordinary reads need no coding
resources or job. Request only needed fields; the usual bound is 100 explicit
targets, with tighter detail limits specified in the focused references.

## Supported edits

Prefer typed jobs for their supported algorithms and ordinary edits. For large
or composed modifications, offer [direct native scripting](references/python-scripts.md#choose-the-route)
with a detached pre-run recovery copy and whole-font **Restore before run**. Dirty and pathless fonts need no Save.
Original task authorization permits the Run action without code review or another
Run question. Saving requires existing or explicit authorization. There is one
script route at every target count. Reads remain save-free. A missing advertised capability remains an installation
gap, not permission to bypass that workflow with a script.

For an advertised mutation job, prefer the shared [conversation workflow](references/edit-workflow.md)
when `workflowCapabilities` includes `edit.workflow.v1`. Use `start_edit_workflow`
with the same operation and scope and a retained idempotency key. An edit request
uses `apply`; an explicit preview uses `preview`. Script-specific Run and recovery
rules are in [the execution contract](references/python-scripts.md). With
`script.apply-authorized.v1`, authorized Apply requests run after internal preparation;
explicit previews still wait. Preparation and polling never execute code themselves. For typed edits, ordinary complete results apply
automatically without saving. Warnings, skipped targets and overwrite approvals
require report review before application. For unresolved decisions and missing
information, prefer the conversation host's available native question tool;
group related questions when they can be answered together. Use native
conversation/tool feedback for routine progress, success and errors. Open
`show_edit_workflow` only when before/after glyph comparisons, interactive
inspection, substantial reports, useful live controls or recovery information
add value, or the user requests a card. Follow [decision questions](references/edit-workflow.md#decision-questions)
without adding another approval for an already authorized action. Every choice
also works in ordinary conversation. “Save and continue”
authorizes one prerequisite whole-font save, then preparation and application;
the resulting edit remains unsaved. Reuse scoped authorization already given.

The existing `start_job`, `get_job`, `apply_job` lifecycle remains available for
explicit low-level job work. Diagnostic jobs finish without application; artifact jobs
publish through `accept_job` to a new directory. Reconcile an uncertain write
using that existing job ID; do not
submit a duplicate. For typed jobs, `discard_job` cancels or restores
the whole job; native scripts use the explicit **Restore before run**
conversation action. Application
is save-free. Successful edits offer Keep without saving, Save and their recovery
action. Typed Keep ends wrapper recovery while preserving native Undo/Redo.
With Automatic Keep enabled, a visible, connected and freshly reconciled
successful result card can Keep after 30 seconds. Failed, partial, blocked and
uncertain outcomes remain manual. Disable Automatic Keep before waiting on a
native question; silence, Skip and dismissal apply no choice. Honor “wait for
my answer” with `auto_keep=false` or the offered opt-out action and retain that
preference until changed. Text-only clients remain manual. When the user's task authorizes persistence after review, call
`accept_job`; it revalidates affected targets, saves the entire document and
closes the rollback window. Use `save_document` only for a specifically
identified document with no active or applied MCP job. Inspect fresh source and
dirty state for preparation, and never save merely to satisfy `start_job`.
Never save, publish an export, close or overwrite a font unless the user's task
authorizes it. The data/action tools expose trusted Python through the separate advertised
`python_script` job; follow [its execution contract](references/python-scripts.md).
There is no plugin reload tool; do not invent an MCP command. An advertised `native_action` is a closed typed job,
not a general script or remote-object interface.
