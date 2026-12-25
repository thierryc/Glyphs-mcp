# Local review

Run from this skill directory using the model project's environment. Use one archive per Python process. For sources without a matching compiled setting, build an anonymous font in memory with fontTools. Use the exact units per em, component transforms, shape order, anchor attachment, direction and actual advances at that master. Use a RecordingPen to retain the fractional outlines. Resolve composites recursively and verify bounds against Glyphs. Write only the in-memory stream. Include the measured kerning table and feature behavior relevant to the proof. A basic Latin subset cannot validate substitutions, full accent coverage or production binaries. Record those limits.

The helper accepts a complete setting as bytes. Preserve the local source. For dirty fonts, use current geometry or independently verify the exact transforms from the saved baseline. A digest, width and bounding box alone cannot reconstruct arbitrary unsaved outline edits. Refuse mismatched settings.

```python
from scripts.review import load_engine, changes

inspect = load_engine(package_path)
initial = inspect(original_bytes)
spacing = changes(initial, "spacing")
# After verified native spacing, build a fresh setting with original pair values.
current = inspect(respaced_bytes)
kerning = changes(current, "kerning")
```

Spacing rows contain the Unicode character, horizontal translation and absolute reviewed advance. Resolve the actual glyph and master ID. For an integer compiled advance of 600 and a source width of 600.25, a reviewed advance of 605 yields 605.25. Skip unchanged rows. Kerning rows contain the character pair, measured amount and reviewed amount. The measured amount is an effective value. It need not be the exact stored value of a new exception.

## Checks to reproduce

- Read the eligible ordinary masters and controls. Verify that an edit on one master does not redirect to the selected layer. Confirm that translated nodes preserve shape, including fractional control points. Check manual component offsets and anchors. Mirror branches and rotated references require the linear part of the actual component transform.
- For a dotted composite, compare the identity transform of the base and the offset from the matching anchors. Inspect the top serif and stem separate from any descending hook. Disable kerning temporarily in the preview if requested, retaining all data. Recheck current preview state after a tab change.
- For each tested left and right outline, intersect the left with the right translated by the left advance plus effective kerning. Use actual contour geometry, including holes. Compare the source, spaced and kerned states and verify the first clear position with a margin appropriate to the design. Preserve deliberate joins. A conservative collision repair is a separate design decision, never a network prediction.
- Resolve glyph and class exceptions in the live direction. If evidence conflicts or two mixed exceptions compete, inspect the shaped result. Check all affected members before broadening a change to a class. Keep an independent expected-value map. Use exact MCP reads in chunks of 100 for stored values before and after. Do not treat a missing address as a stored zero.
- Sample compatible outlines and effective adjustments between masters. A linear blend of outlines and values is a diagnostic. For production verification use actual compiled settings, mapped axes and feature shaping when available and authorized. Test extrema and interior locations. A clean master can still collide between masters.
- If a script fails, inspect the existing job and every affected layer before deciding on restoration. Never retry an uncertain write. Preserve later user work. When continuing to another workflow, disclose which recovery snapshot ends and which baseline the next one captures.

## Example requests

- Review all masters with Spacecraft 2, leaving kerning alone. Return the spacing review, key and attachment holds and any collisions. Do not edit on a review-only request.
- Space the approved control first, then space and kern every master. Apply verified corrections in phases, check the model again on the respaced inputs, verify inherited pairs, and leave the result unsaved unless saving was requested.

The companion scripts/contacts.py checks decomposed, closed skia-pathops paths in native coordinates. Pass dictionaries with identical glyph keys for paths and advances. Call inspect_pairs(paths, advances, effective) twice with a zero callback and with a callback returning resolved kerning. A missing effective value raises an error. An optional positive margin flags a second test at closer spacing. It is a diagnostic and does not guarantee a minimum distance. Use interpolate on compatible RecordingPen sequences for sampled proofs. Do not confuse the presence of a stored adjustment with its use by the shaper.
