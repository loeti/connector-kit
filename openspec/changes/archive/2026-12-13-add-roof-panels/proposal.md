# Proposal

## Why

A gable roof is only closed when its two sloped sides and its triangular ends are. The roof skin
and the gable walls should belong to the roof, so they come off together with it, and they should
be held like the box's walls: panels in slots at the connectors, flush with the outside, instead of
a new way of holding panels.

## What Changes

- **Roof skin:** ridge and eave connectors can carry a **roof panel slot** on each side face of a
  rafter socket that faces a beam arm, flush with the roof's outer side, so a panel fills the field
  between two rafter pairs and between the eave and ridge beams, like a box wall between arms.
- The slots and the panel stop where they would run into the beam socket, so the beams stay
  axis-aligned and the eave connector still stands on corner shoes and saddles.
- **Gable walls:** ridge and eave connectors can carry a **gable panel slot** on the underside of
  each rafter socket, flush with the gable's outer side, so a panel closes the triangle between the
  two gable rafters. With corner shoes the gable wall is flush with the box end.
- The gable side (−Y or +Y) is chosen explicitly, because the same eave connector, turned 180°
  about Z, serves the opposite eave and then has its gable on the other side.
- Gable eave connectors get a **foot** under the gable panel's lower corners, so the gable wall
  stands on the roof and lifts off with it instead of staying on the box.
- The gable panel is a pentagon: two edges along the rafters, a horizontal base on the feet, and
  two short vertical edges where it passes the eave connectors' hubs.
- Panel sizes follow from the box width and the pitch and are reported in the customizer: the
  roof panel's length along the rafters and the gable panel's base, edges and height; the roof
  panel's width is cut like the beams between its rafter pairs.
- Slot sizing, defaults, the thickness cap and centered screws are the existing panel-slot rules,
  shared between box and roof connectors.
- The customizer offers "Roof panels" (off by default) and "Gable panel" (none, −Y side, +Y side)
  for roof connectors, with the shared panel parameters and pieces of the panels as reference.

Depends on `add-roof-connectors`.

## Capabilities

### New Capabilities
<!-- none -->

### Modified Capabilities
- `panel-slots`: roof panel slots and gable panel slots on rafter sockets, where they start, and
  the gable panel's shape.
- `cut-lengths`: roof panel and gable panel sizes from the box width and the pitch.
- `customizer`: roof panel and gable panel parameters and reference panels for roof connectors.

## Impact

- `RoofConnectorConfiguration` gets roof panels on/off and the gable side; `RoofLayout` adds
  `PanelSlot`s built in each rafter socket's own frame and rotated with it.
- The panel sizing rules move into a type shared by `ConnectorLayout` and `RoofLayout`.
- Roof cut-length report, customizer parameters, tests, previews ("Box with roof" gets skin and
  gable walls), README.
- Box connectors and their panel slots are unchanged.
