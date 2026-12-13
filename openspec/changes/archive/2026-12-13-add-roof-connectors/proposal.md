# Proposal

## Why

So far the kit builds boxes and frames whose top can only be flat. A gable roof needs joints at
an angle that the six axis directions can't express: two rafters meeting at the ridge, and each
rafter meeting the eave. The roof should also come off without tools, for example to open a
greenhouse or a cabinet, so it must locate itself on the box instead of being screwed to it.

## What Changes

- New **roof connectors** with a freely chosen **roof pitch** (15° to 60°). The pitch is the only
  roof dimension the printed parts depend on; the roof width only matters for cut lengths.
- **Ridge connector:** two rafters at ±pitch and the ridge beam along the roof (one arm at a
  gable, two for an intermediate rafter pair).
- **Eave connector:** one rafter rising at the pitch and the eave beam along the roof (none, one
  or two arms), with an optional **saddle**: a channel open at the bottom that sits over the
  box's top stock, so the roof lifts off and still can't slide sideways.
- Optional **saddle screw** through the outer saddle wall to fix the roof when it shouldn't come
  off.
- Rafters are cut square; each rafter axis runs through the centers of its ridge and eave
  connectors, so the rafter cut length follows from the box width and the pitch.
- Screws in roof connectors sit on the faces towards the inside of the roof.
- The customizer gets a **connector type** (box connector, ridge, eave). The roof connectors
  share the stock, clearance, wall and screw parameters, and the description reports rafter cut
  length, ridge height and beam deductions for an optional box width.

## Capabilities

### New Capabilities
- `roof-connectors`: geometry and placement rules of the ridge and eave connectors, the saddle
  and their screws.

### Modified Capabilities
- `customizer`: the single model gains a connector type with roof parameters and a roof cut-length
  report.
- `cut-lengths`: rafter cut length and ridge height from the box width and the pitch.
- `target-constructions`: a gable roof on a box as a new target construction.

## Impact

- New ConnectorKit types for the roof connectors with their own layout; `Socket`, `Hub`,
  `ScrewHole` and the sizing rules are reused. `ConnectorLayout` and the box connectors don't
  change, so existing models stay identical.
- `ParametricConnector` and `main.swift` (connector type, roof parameters, description).
- New tests, a preview per roof connector, README section.
- Out of scope, as follow-up changes: the gable wall (`add-gable-panel`), eave overhang, a hinged
  ridge, gussets on roof connectors.
