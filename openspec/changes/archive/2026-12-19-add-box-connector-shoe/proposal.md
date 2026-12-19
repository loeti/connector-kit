# Proposal

## Why

Boxes built with the kit can't be stacked securely: the bottom corners of an upper box rest on the
top corners of the lower box, but nothing stops the upper box from sliding off. The eave connector
already solves this for the roof with a corner shoe that lifts off; box connectors should be able
to stand the same way on the connector below them.

## What Changes

- A box connector can have a shoe: short walls hanging down from its bottom, half the clearance
  outside the faces of the connector below, so it stands on that connector's flat top, can't slide
  sideways and lifts off.
- One switch per side face (±X, ±Y) chooses where a wall goes: two neighbouring walls for a box
  corner, one wall on the outside for a connector along a box edge.
- A wall is only possible on a side face without an arm and without a panel slot, and a shoe only
  on a connector without an arm or panel slot towards −Z, because the connector below sits there.
  The reducing sleeve gets no shoe.
- Each wall runs along the connector's whole bottom on its face and reaches the outside of a
  neighbouring wall, so two walls close the corner. A collar above the bottom joins the walls to the
  connector, like the eave corner shoe.
- Shoe depth: half the stock size by default, or a custom value.
- The shoe adds no height: stacked boxes are as high as both boxes together, so cut lengths don't
  change.
- Customizer: "Shoe wall on ±X/±Y" switches for the faces that can have a wall, and "Shoe depth"
  while at least one wall is on.
- A new target construction: a box corner for stacking.

## Capabilities

### New Capabilities
- `connector-shoes`: shoe walls on box connectors, where they can go, their size and placement,
  and standing on the connector below.

### Modified Capabilities
- `customizer`: shoe parameters for box connectors.
- `target-constructions`: a box corner with a shoe for stacking.

## Impact

- `ConnectorConfiguration` gets an optional shoe (walls and depth), `nil` by default, so existing
  callers and models are unchanged.
- `ConnectorLayout` resolves the walls that apply and builds the shoe; `Connector` adds it to its
  body.
- A general shoe component with walls on any side faces; the eave's `CornerShoe` is built from it.
- `ParametricConnector` gets the shoe parameters.
- Tests, a preview of two stacked box corners, README.
