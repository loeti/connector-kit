# Proposal

## Why

A gable eave connector on a corner shoe and the box's top corner below it are two parts, and the
roof lifts off. For a roof that stays on the box, such as a fixed shed or greenhouse, the two parts
should be printed as one: fewer joints, no shoe to rattle, and the box's top stock and the eave
beam can share one connector. Without the box's stock along the gable end, the gable wall and the
box end wall can be one panel.

## What Changes

- A new eave support "Box corner": the eave connector and a box's top corner become one printed
  part. The eave hub sits directly on the corner's hub, where a +Z arm would be, so it stands at
  the same height as every other eave hub, and rafters, beams and panels keep their sizes.
- The box part always has the post (−Z). Its stock along the eave (on the side away from the
  gable, below the eave beam) and its stock along the gable end (−X, under the rafter) can each be
  switched off. The gable side (−Y or +Y) is chosen like on the corner shoe.
- The box part keeps the box connector's gussets, panels between arms and screws. Its screws never
  go on top (+Z), where the eave part sits.
- With a gable panel and the box's stock along the gable end, the gable foot rests on that stock as
  before. Without that stock there is no foot: the gable wall continues down as the box end wall,
  one panel, held by a slot on the post's face towards −X that continues the gable slot down to the
  socket end. The lower box corner holds the panel's bottom; the eave part doesn't hold it towards
  −Z. Without the box's stock along the eave, the box's side wall can reach up to the eave beam,
  held by slots under the eave beam and on the post, flush with the outside.
- Customizer: "Box corner" in "Eave support", with gable side, two switches for the box stock,
  gussets, the "Panel between …" switches of the box part, and a "Box height" (report only) for
  the size of the combined gable and end wall panel.
- A new target construction: a gable eave connector fixed on a box corner.

## Capabilities

### New Capabilities
- `eave-box-corners`: the eave connector joined to a box's top corner in one part: where the box
  part sits, its optional stock, its gussets, panels and screws, and the gable wall continued as
  the box end wall.

### Modified Capabilities
- `roof-connectors`: the eave support gets a fourth option; the one-piece rule covers the box part.
- `cut-lengths`: size of a gable panel that continues as the box end wall.
- `customizer`: the box corner support and its parameters.
- `target-constructions`: a gable eave connector fixed on a box corner.

## Impact

- `EaveSupport` gets a case `.boxCorner(BoxCornerOptions)`; existing callers and models are
  unchanged.
- `RoofLayout` builds the box part from a `ConnectorConfiguration` below the hub and the post slot;
  `RoofConnector` adds them to its body. `ConnectorLayout` needs a way to keep a full hub for a
  box part with only the post.
- `ParametricConnector`: new support choice and parameters; roof cut-length report.
- Tests, a preview, README.
