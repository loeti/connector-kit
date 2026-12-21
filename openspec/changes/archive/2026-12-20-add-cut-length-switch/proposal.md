# Proposal

## Why

The customizer shows the model description above the parameters. With the cut-length report of a
box corner with panels, or of an eave connector with roof and gable panels, it runs to several
paragraphs and pushes the parameters out of view. The generated customizer can't collapse it.

## What Changes

- A new parameter "Show cut lengths", off by default. Only while it is on does the description
  report the cut lengths of the stock and the panels; otherwise it ends with a hint to the switch.
- A note that a pass-through is ignored stays in the description either way, because it explains
  the current configuration, not a cut length.
- "Box width" and "Box height" of roof connectors are only offered while the cut lengths are shown,
  because they only feed the report.

## Capabilities

### New Capabilities

### Modified Capabilities
- `customizer`: the cut-length reports appear on request; the roof's box width and height parameters with them.

## Impact

- `Sources/Connectors`: the new parameter, the description and the roof's box size parameters.
- `CutLengthReport` exposes the note for an ignored pass-through.
- No change to the library's geometry or reports.
