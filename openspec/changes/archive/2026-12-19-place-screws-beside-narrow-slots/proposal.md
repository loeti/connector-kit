# Proposal

## Why

A screw on a face with a panel slot is always centered in the slot, so it can be driven before the
panel goes in. With a thin panel, such as 4 mm plywood, the slot is only 4.2 wide: the screw's
countersink doesn't fit between the slot walls, while most of the face beside the slot is free.

## What Changes

- A screw on a slotted face goes on the wider of the face's two parts: inside the slot, or on the
  free part of the face beside the slot (from the slot's inner wall to the opposite edge), centered
  across that part. If both are equally wide, it stays in the slot.
- With the default panel (13.7 slot, 8.5 free) nothing changes; a 4 mm panel puts the screw on the
  18 wide free part.
- The same rule applies to a rafter screw on the face with a gable slot.
- Customizer: with screws on, a switch per arm of a box connector ("Screws in +X arm", on by
  default) leaves out that arm's screw holes, for stock that is glued in. The library already
  takes an arm without screws (`Arm(_, screws: [])`).

## Capabilities

### New Capabilities
<!-- none -->

### Modified Capabilities
- `panel-slots`: where a screw goes on a face with a slot or a gable slot.
- `customizer`: a screw switch per arm of a box connector.

## Impact

- `ConnectorLayout.center(of:)` / `screwPlacements(for:)` and `RoofLayout.rafterScrewOffset` use one
  shared rule for the screw position across a slotted face.
- `ParametricConnector` gets the per-arm screw switches.
- Tests for thin panels on box and roof connectors; README bullet about screws in slots.
