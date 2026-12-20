# Design

## Context

An eave connector (`RoofConnector`, `RoofLayout`) has its hub at the origin, the rafter rising
towards −X and the eave beam along Y. Its supports are an `EaveSupport` enum: none, saddle and
corner shoe. The corner shoe makes it stand centered on a box's top corner, 27 above that corner's
center, with the gable on −Y or +Y. Box connectors are built by `Connector` from a
`ConnectorConfiguration` through `ConnectorLayout`, which owns the rules for sockets, screws,
gussets and panels between arms. The gable panel stands on a foot on the hub's underside plane and
its slots end there (`RoofLayout.gableFoot`, `outline(of:)`).

## Goals / Non-Goals

**Goals:**
- One printed part: the gable eave connector and the box's top corner under it.
- The box part follows every box connector rule (sockets, gussets, panels between arms, screws)
  without duplicating it.
- Heights, rafter lengths, beam deductions and roof panel sizes stay the same as with a corner
  shoe, so a roof can mix both.

**Non-Goals:**
- Box corners under ridge connectors or under intermediate eave connectors (saddles stay).
- Shoe walls for stacking, pass-through, or "Screws in … arm" switches on the box part.
- A box part with more arms than a top corner (no tee along the eave, no second post).

## Decisions

### A fourth support: `EaveSupport.boxCorner(BoxCornerOptions)`
`BoxCornerOptions` holds `gableSide` (−Y/+Y, like `CornerShoeOptions`), `hasGableEndStock` (the
−X arm), `hasEaveStock` (the Y arm on `gableSide.opposite`), `gussets: GussetStyle` and
`panelSlots: PanelSlots` with `betweenArms` pairs in the box part's own frame, carrying their own
panel thickness and slot depth (side-face slots are ignored). The customizer fills them from the
same shared "Panel thickness" and "Slot depth" as the roof panels, so all panels share them unless
overridden.
Like the corner shoe, `RoofLayout.gableSide` takes the box corner's side when a gable panel is on.

Alternative: a separate connector type that glues a `Connector` and a `RoofConnector` together in
the customizer. Rejected: the gable foot, gable slot ends, screw rule and cut-length report all
need to know about each other, which is the roof layout's job.

### The box part is a `Connector` translated down by one hub
`RoofLayout.boxCornerConfiguration` builds a `ConnectorConfiguration` with arms −Z, optionally −X
and optionally `gableSide.opposite`, the roof's socket, socket depth, screw and screws per arm, and
the options' gussets and panels. `RoofConnector.body` unions `Connector(configuration)
.translated(z: -hubSize)`. Because `Connector` subtracts its own cavities, and the eave part's
cavities are subtracted after the eave union, nothing of either part protrudes into the other's
sockets: the box part lies entirely below z = −13.5 and the eave part's sockets above it (the gable
slot is already clipped at the hub's underside).

Order matters at one place: the eave union must not be subtracted by the box part's cavities, and
vice versa. Union `Connector` (already finished) with the eave part's union before the eave
subtraction; the eave cavities (rafter, beams, saddle screw) don't reach below z = −13.5, so this is
safe. The one-piece and stock-overlap tests guard it.

### Full hub for the post alone: `ConnectorConfiguration.keepsHub`
With only the post, `ConnectorLayout` sees a straight connector and replaces the hub by a stop lip,
starting the socket half a lip from the center. A new package-level flag (`keepsHub`, default
`false`) makes `hubLength` return the outer size on every axis and suppresses the stop lip opening.
It is set for every box part, so a post with one horizontal arm and a post alone behave the same.
It also suppresses side-face panel slots, which the box part never requests anyway.

Alternative: a phantom +Z arm. Rejected: it would add gussets and outer sides towards +Z and still
make the post alone a straight connector along Z.

### Outer sides fixed by the gable side: `ConnectorConfiguration.fixedOuterSides`
The box rule derives a pair's outer side from the arms along the third axis and falls back to the
− side without one. For the box part that is wrong whenever a stock is off: on a +Y gable without
the eave stock the −X/−Z pair would sit on −Y, inside the box; without the gable-end stock the
eave-arm/−Z pair would sit on −X. A package-level `fixedOuterSides` (default empty) takes
precedence along its axes in `ConnectorLayout.outerSide(along:)`, which gussets and corner panels
use, and `screwSides(for:)` never offers those faces. `RoofLayout` sets {+X, gable side, +Z} for
every box part, so gussets, panels and screws follow the gable side, with or without gussets.

### Gable foot and post slot
- With the gable-end stock, `gableFoot` stays as it is: it now fuses with the −X socket's top
  instead of resting on it.
- Without it, `gableFoot` is `nil` and `RoofLayout.postGableSlot` adds a `PanelSlot` on face −X,
  flush edge `gableSide`, length along Z from the post's socket end (−hub/2 − hub − depth) to the
  eave hub's underside (−hub/2), sized by `gablePanelSizing`, i.e. the same thickness override and
  slot depth as the gable slots. It joins the eave union, since it spans both hubs' heights. The
  rafter's gable slot already ends at −hub/2, so the two slots meet in one line.

### Side wall up to the eave beam
Without the eave stock there is no arm for a panel between the eave direction and the post, so the
box rule ignores that pair. `RoofLayout` takes it as the side wall instead (`eaveWallPair`): a
`PanelSlot` on the post's face towards the eave, from the socket end to the eave hub's underside,
and one under the eave beam socket, both flush with +X, sized by the pair's thickness override.
They join the eave union like the post gable slot. Requesting it through the same pair keeps the
thickness override and the customizer label family; the customizer calls it "Side wall between
… and −Z" to show it differs. The post screw lands on that face (it is the first inside face), so
`boxCornerConfiguration` gives the post explicit screws with the slot offset of
`PanelSizing.screwOffset`. The wall is one hub taller than a wall under the box's top stock.

### Reference geometry
`InsertedRoofStock` adds the box part's stock (`InsertedStock` of the box configuration,
translated). `InsertedRoofPanels` adds the box part's `InsertedPanel` and, without the gable-end
stock, extends the gable piece down along the post slot instead of cutting it at the foot.

### Cut-length report
The box part's stock is reported like a box corner's (27 off at that end). With a continued gable
wall the report uses a new "Box height" parameter H (default 500, report only) and adds
H − hub + gableBaseLift to the gable panel's height and vertical edges, keeping its base width.

### Customizer order
After "Eave support = Box corner": gable side, "Box stock along the gable end", "Box stock along
the eave", gussets and overhang (only if the box part has a horizontal arm), the "Panel between …"
switches of `ArmSet(box arms).panelPairs` (reusing `cornerPanels`, whose names use the box part's
directions), then the roof panel parameters, then "Box height" when it applies.

### Print orientation
The part prints on +X like an eave connector: hub, beam sockets, box hub, post, eave-side box arm
and the +X gusset all end at x = 13.5. The −X arm and its gussets lie on the far side.

## Risks / Trade-offs

- [Tall part, 96 mm, printed on its side with the rafter overhanging] → Same orientation and
  overhangs as the eave connector today; the box part adds only straight sockets on the bed.
- [Translating a finished `Connector` and unioning it skips subtracting eave cavities from the box
  part and vice versa] → The parts meet only in the plane z = −13.5; stock-overlap tests for every
  combination of box stock and gable panel catch any cavity that gets filled.
- [`keepsHub` touches `ConnectorLayout`, used by every box connector] → Default `false`; existing
  geometry and cut-length tests must stay green.
- [The continued gable wall isn't held towards −Z by this part] → Accepted by design; the lower
  corner's panel slot carries it, and the README says so.
- [The panel is 0.2 narrower than a box end wall cut by the box rule] → Within the cutting
  tolerance, like other deductions below 1 mm; the narrower size fits both slots.
