# Box connectors, panels and stacking

Sizes on this page are for 22 mm stock with the default parameters.

## Constructions

A connector has a socket (arm) along any of the six axis directions. Turning arms on and off,
and choosing whether the stock passes through, gives the
[target constructions](../openspec/specs/target-constructions/spec.md):

![A three-way corner, an extension, a tee joining a stock to a perpendicular stock, and a tee joining three stocks](../Images/connectors.png)

| Construction | Arms | Other parameters | Size |
|---|---|---|---|
| Reducing sleeve (adapter) | none | pass-through X, stock 13, outer size 22 | 22 × 22 × 22 |
| Extension of two stocks | −Y, +Y | 2 screws per arm | 27 × 51 × 27 |
| Tee joining three stocks | −X, +X, +Y | | 77 × 52 × 27 |
| Tee joining a stock to a perpendicular stock | −X, +X, −Y | pass-through X, no gussets | 77 × 52 × 27 |
| Corner with two stocks | +X, +Y | | 52 × 52 × 27 |
| Corner with three stocks | +X, +Y, +Z | | 52 × 52 × 52 |
| Box corner for stacking | +X, +Y, +Z | Shoe wall on −X and −Y | 54.5 × 54.5 × 63 |
| Gable eave fixed on a box corner | eave connector, eave beam +Y | Eave support "Box corner", gable side −Y, both box stocks | 53.6 × 52 × 96.4 |


## Panel slots

Connectors can also hold panels, such as plywood sheets: a
[panel slot](../openspec/specs/panel-slots/spec.md) is a pair of walls on a socket face that the
panel slides into. With the default parameters a slot takes a 13.5 mm panel, 11 mm deep.

![An extension holding two panels at a box edge, a corner holding a frame infill, a tee holding two panels, and a three-way corner holding the three sides of a box](../Images/panels.png)

| Construction | Arms | Panels | Where the panels sit |
|---|---|---|---|
| Box edge | −X, +X | Panel slot on +Y and +Z | along the stock; two slots on neighbouring faces form a box corner with the stock inside |
| Frame with an infill | +X, +Y | Panel between +X and +Y | in the corner between the arms, flush with the bottom |
| Tee with two infills | −X, +X, +Y | Panel between −X and +Y, between +X and +Y | one panel in each corner |
| Box corner | +X, +Y, +Z | all three "Panel between …" | the three sides of a box, flush with the outside |

- **Along the stock:** straight connectors (an extension, or a single arm as an adapter with
  stop) take slots on any side face, running along the whole connector. A single slot, or two on
  opposite faces, is flush with the edge in the positive direction.
- **Between arms:** any two perpendicular arms of a corner or tee can hold a panel. Both arms get
  a slot on the outer side, where the gusset sits; the gusset takes the place of the outer slot
  walls. If the third axis has arms in both directions, the panel sits on the − side.
- **Screws:** a screw on a slotted face goes on the wider part of the face: in the slot, so it can
  be driven before the panel goes in, or beside the slot of a thin panel, whose slot is too narrow
  for the countersink (a 4 mm panel leaves 18 mm beside its 4.2 mm slot). Screws stay off the outer
  sides, where gussets and corner panels sit flush.
- **Cut lengths:** measured over the connectors, cut a panel between arms like the stock along
  its edges. A 1000 × 600 frame takes stocks of 946 and 546 and a 946 × 546 panel.
- **Thickness per panel:** each panel can have its own thickness, such as a thick floor with
  thinner walls. "Thickness of panel …" next to each switched-on slot or panel keeps "Same as
  panels" or takes its own value. The outer wall stays flush with the outside, so only the inner
  wall moves: an 18 mm floor in a box corner with 13.5 mm walls gets an 18.2 mm slot, its walls
  still flush with the bottom.

The reducing sleeve doesn't offer slots.

## Stacking boxes

A box connector can stand on the connector below it, so boxes built with the kit stack: a
[shoe](../openspec/specs/connector-shoes/spec.md) is a set of short walls hanging down from the
connector's bottom, 0.1 mm outside the faces of the connector below. The box above can't slide off
but lifts straight off.

- **Walls:** "Shoe wall on …" switches one wall per side face. A box's bottom corner takes walls on
  its two outer sides, a tee or extension along a bottom edge one on its outer side. Each wall runs
  along the connector's whole bottom, and two walls close the corner.
- **Where:** only on side faces without an arm or a panel slot, and only on connectors without an
  arm or a panel slot towards −Z, where the connector below sits.
- **Size:** walls as thick as the socket wall, reaching down half the stock size (11 mm) unless
  "Shoe depth" says otherwise. A collar above the bottom joins them to the connector.
- **Height:** the shoe adds no height. Two boxes 500 mm high stack to 1000 mm, with the stock cut
  as without a shoe.
- **Print orientation:** the bottom isn't flat with a shoe. Print the connector on the outer side
  of a wall, such as −X for the box corner: the wall lies on the bed, and only the 2.5 mm step from
  the wall to the face above needs support.

[← Connector Kit](../README.md)
