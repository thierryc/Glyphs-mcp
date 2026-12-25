---
name: glyphs-mcp-spacecraft
description: Use local Spacecraft 2 or Space Craft 2 to space or kern a Glyphs 4 font through Glyphs MCP. Review each master, preserve components, and verify spacing before kerning.
metadata:
  surface: glyphs-mcp-v2
---

# Glyphs Spacecraft

Use this workflow for explicit Spacecraft 2 requests. For ordinary reference spacing use [Glyphs Spacing](../glyphs-mcp-spacing/SKILL.md). Spacecraft 2 runs locally and returns suggestions. Glyphs MCP reads and edits the document. The app does not ship the model.

## Establish the source

1. Follow [connection setup](../glyphs/references/connection-session.md) and [document targeting](../glyphs/references/document-targeting.md). Use one exact document ID. Record dirty state, generation, units per em, axes, grid, [master IDs](../glyphs/references/master-reads.md) and any approved controls. Reconcile an active workflow before another edit. Keep unsaved work. Never save or export merely to meet a prerequisite.
2. Inventory ordinary layers, special layers, keys, components, anchor dependencies and kerning groups. Use [exact layer reads](../glyphs/references/layer-reads.md) in batches of at most 100. Read both glyph and layer keys through a scoped native preflight where required. Preserve marks, tabular advances, alternate layers, user exceptions and intentionally assembled parts. Track supported and excluded glyphs separately. An all-master request includes every actual master, even if no change is recommended.
3. Use a trusted local copy of the model with its Python environment. Keep font data local, outside training. Use anonymous IDs in reports. If a package, setting or dependency is missing, say which one. Never substitute the built-in spacing algorithm for Spacecraft.

## Run the model

Use the extended guided editor when existing spacing is usable. The adapter verifies the complete local archive by SHA-256 before import. It supports the extended and localized review archives from milestones 145 and 144. Locate them in the model project's build/spacecraft2-training/milestone-145 or milestone-144 folder. Use the project Python with NumPy, fontTools, uharfbuzz and skia-pathops. Check each archive with its own --check after verifying the digest. For an already authorized, matching binary setting run

```sh
"$PYTHON" scripts/review.py "$PACKAGE" "$SETTING" spacing
"$PYTHON" scripts/review.py "$PACKAGE" "$RESPACED_SETTING" kerning
```

For variable binaries supply repeated --axis TAG=VALUE arguments using mapped user coordinates. Match actual master geometry. A default instance or a stale disk copy cannot represent every master. For a native source use the in-memory method in [Local review](references.md). Inspect full status and shaping holds. Use H O n o as guides only when trustworthy. With placeholder metrics obtain a reviewed guide set or use a separately verified reconstruction package. Do not extrapolate predictions to unsupported scripts.

## Space first

- Start with the requested control master. Compare upright positions, top serifs, tails, dots, sidebearings and widths in context. A negative left bearing can be correct. Preserve a user-approved control. Derive offsets for other masters from their own outlines and references. Avoid copying the same numeric offset throughout a designspace.
- Apply an integer translation to the original fractional coordinates and the advance delta to the original width. Move foreground nodes, positioned components and anchors together. Compensate manually positioned references with their actual transforms. Keep ownership of metric keys. Check automatic alignment on the live component, base origin, anchor pair and inherited width. For a dotted letter made from a dotless base, space the base once. Realign the composite. Check the dot remains attached. Equal advances alone do not prove correct placement.
- Inspect contact holds with actual outline intersections. Track any designer-authorized exception separately from the model. If spacing alone is requested, leave kerning unchanged. If both are requested, record pairs needing repair and require a clean final contact pass. Never apply raw rejected model offsets automatically.
- Use [native scripting](../glyphs/references/python-scripts.md) for coordinated edits with dependencies. Preflight every target before the first change, preserve [fractional precision](../glyphs-mcp-development/references/native-precision.md) and use the existing authorized workflow. Re-read all edited layers and their dependents. Reconcile cached rounded bounds with the actual node and anchor positions. Never repeat a failed or uncertain delta without comparing the current state. Rebind after restoration.

## Kern second

1. Rebuild each analysis setting from the verified post-spacing state. Discard pre-spacing pair suggestions. Resolve [exact native keys](../glyphs/references/kerning-reads.md) and distinguish absent, explicit zero, class, mixed and glyph exceptions. Honor direction. Map approved model rows using reviewed and original values. Preserve disagreement and normalization holds. When different class members need distinct values, inspect the affected members and use scoped exceptions.
2. Independently inspect pairs with missing adjustments, descenders, overhangs, diacritics and marks. Model coverage of existing addresses does not guarantee that absent pairs were checked. Check shaped glyph sequences, ligatures, alternate forms and interpolation where supported. Use the smallest justified adjustment that clears the outlines with design-appropriate room. Keep deliberate joins. Record optical changes separately from collision repairs.
3. Use [exact edits](../glyphs/references/kerning-edits.md) for supplied maps. For a coordinated, computed operation over interdependent masters and groups, use a scoped native script with expected source values, recovery, and exact readback of every result. Do not bypass a rejected write. Verify inherited pairs and unaffected controls as well as the stored addresses.

## Finish

Compare kerning off and on in each master. Include HHHOHH, nonono, AVAYAW, To, Wa, minimum, dotted and dotless repeats, qj, fj, accent sequences and the user's text. Test intermediate locations and report their sampling density. Review spacing rhythm as well as collisions. Investigate regressions and recheck after changes. Keep the user's preview preference. Report actual master coverage, changed counts, exclusions, unresolved contacts and save status. Save only when authorized. Recovery applies to the current workflow and session.
