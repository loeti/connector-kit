# Design

## Context

Connectors are built in three layers (see the README and `connector-layout`):

- `ConnectorConfiguration` holds what the user asked for, without any geometry.
- `ConnectorLayout` applies the rules: it decides which parts exist, where they go and how big
  they are. It already knows the straight axis (`straightAxis`), the hub length along it
  (`hubLength(along:)`, which is the stop lip or 0 with pass-through) and the socket dimensions.
- Components in `Components/` (`Socket`, `Hub`, `Gusset`, `ScrewHole`) only draw what they are
  given. `Connector` unions all outlines and then subtracts all cavities.

The code is implemented by the project owner; this design names the pieces and the decisions so
the implementation can follow them step by step.

## Goals / Non-Goals

**Goals:**
- Panel slots as one new component, placed by one new rule in the layout, like gussets.
- The default configuration and the default customizer model stay unchanged.

**Non-Goals:**
- Resolving screw holes that end up under a slot.

## Decisions

### Configuration: requested faces plus optional sizes
`ConnectorConfiguration` gets a value such as `panelSlots: PanelSlots`, with
- `faces`: the requested faces (`[DirectionalAxis<D3>]` or a set), empty by default,
- `panelThickness: Double?` and `depth: Double?`, where `nil` means "use the rule's default".

`nil` instead of a stored default keeps the rule in one place: the default depends on the socket
dimensions, which the configuration doesn't compute. Alternative considered: store 13.5 and 11
as defaults; rejected because they would be wrong for any other stock size.

The configuration keeps exactly what was requested, also faces that will be ignored, the same way
it keeps an ignored pass-through axis.

### Layout: one rule, returning ready-to-draw slots
`ConnectorLayout` gets `panelSlots: [PanelSlot]` that
1. returns nothing unless `straightAxis` is set and there is at least one arm,
2. drops faces along the straight axis and duplicates,
3. resolves the panel thickness (`min(requested ?? outerWidth / 2, stock width)`) and the depth
   (`requested ?? stock width / 2`),
4. picks the outside edge: away from the only neighbouring slot, otherwise the positive
   direction of the axis across the face,
5. computes the slot's range along the axis: from the hub face (`hubLength(along:) / 2`) plus the
   socket depth on each side that has an arm.

Neighbouring slots are the other requested slots on a different axis than the face. With exactly
one, the outside edge is that slot's face reversed (`neighbour.opposite`); otherwise it is the
across axis `face.axis.third(with: stockAxis)` towards `.positive`.

Alternatives considered:
- A pinwheel rule that rotates the edge around the stock axis from face to face. Rejected: it
  was meant to keep neighbouring slots apart, but slots on different faces can't overlap anyway
  (each stays outside its own face and within that face's width), so it only added complexity.
- Always the positive edge. Rejected: for two neighbouring slots the result depended on the
  signs of the faces, putting the stock outside the box corner for +Y/+Z but inside for −Y/−Z.
- A user-selectable edge per slot. Deferred to corners and frames, where the outside of a frame
  decides the edge and no fixed rule can know it.
- Let the component decide its edge. Rejected because rules live in the layout.

### Component: `PanelSlot` draws two walls
A new `PanelSlot: Geometry3D` in `Components/` gets the face direction, the flush edge direction,
the range along the stock axis, the face's distance from the axis (`outerWidth / 2`), the slot
width (panel thickness + clearance), the wall thickness and the depth. Its body is two boxes;
`BoundingBox3D { axis in range }.solid` from `AxisHelpers.swift` builds a box from one range per
axis, which avoids rotating anything.

Wall positions across the face, measured from the flush edge `e` (= ±outerWidth / 2) inwards:
outer wall from `e` to `e ∓ wallThickness`, inner wall from `e ∓ (wallThickness + slotWidth)` to
`e ∓ (2 × wallThickness + slotWidth)`.

### Connector: slots join the union
`Connector` adds the slots to the `Union` together with hub, socket outlines and gussets. They sit
outside the sockets, so the later subtractions don't touch them.

### Inserted panel: computed by the layout, drawn like the stock
`ConnectorLayout.panelPieces(length:height:)` returns one box per slot, the same way
`stockPieces(length:)` does for the stock, and `InsertedPanel` draws them like `InsertedStock`.
Across the face the panel starts half the clearance inside the outer wall and is as thick as the
resolved panel thickness; out of the face it stands `height` from the face; along the stock it
covers the connector and continues `length` beyond the hub on each side that has an arm.
The layout computes it because it knows the panel thickness and clearance separately; the
`PanelSlot` component only knows the slot width.

### Customizer: conditional parameters
In `ParametricConnector.swift`, a function like `panelSlots(arms:)` reads the slot parameters only
when the arms are straight and not empty, and only the switches for the four faces parallel to
the axis. The panel thickness and the depth each use a choice ("Half the socket size" /
"Custom", "Half the stock size" / "Custom") with a conditional value, the same pattern as
`wallRule` with its `WallSizing` choice. Passing the arms in avoids declaring the arm parameters
twice.

## Risks / Trade-offs

- [A slot narrower than the screw head leaves no room to drive the screw] → The countersink is
  cut into the socket wall only, so the slot walls stay intact, but the head can't pass between
  them. Choose a thicker panel, a smaller screw or no screws; a rule for this can follow.

### Panels between arms: a second kind of request
`PanelSlots` gets `betweenArms`, a list of arm pairs (an unordered pair type such as `ArmPair`),
next to `faces`. The layout turns each valid pair into two `PanelSlot`s, one per arm, reusing the
component unchanged:
- face: the other arm's direction (the +X arm's slot sits on its +Y face for the pair +X/+Y),
- flush edge: the outer side along the third axis, chosen like the gusset's side,
- length: from the hub face to the socket end along the arm,
- the same panel thickness, depth and wall thickness as side-face slots.

The two slots overlap in the corner; their walls lie at the same heights, so the union is one
L-shaped slot. The gusset stays and replaces the outer walls: `PanelSlot` gets `drawsOuterWall`,
and the layout sets it to false for slots of a pair that has a gusset. Which pairs have one is read
from the gusset rule's result (`gussets`, compared as `ArmPair`), so the rule isn't repeated. The side of a gusset
and of a corner panel come from one helper (`outerSide(across:)` or similar), so both always agree.

Screw holes on a slot face are centered in the slot by the existing rule, which looks up slots by
face; with two panels on one arm (a tee's middle arm) each face has its own slot.

Alternatives considered:
- Panels requested by plane (XY, XZ, YZ). Rejected: a tee has two corners in the same plane that
  can hold separate panels.
- Drop the gusset of a pair with a panel. Rejected after testing: the gusset doesn't block the
  panel, since it lies under it on the outer side, and keeping it makes the corner stiffer.
- Keep the outer walls next to the gusset. Rejected for looks: the walls stick out straight past
  the gusset's arc. Without them the panel's outer face is open near the socket ends (about
  14 mm of 25 with overhang 8), which is accepted.
  This holds as long as gusset and slot walls share their side and thickness; a selectable slot
  wall thickness would have to change the gusset too.

### Corner side and outer sides
`cornerSide(for:)` gives the side a corner panel sits on: `ArmSet.outerSide(along:)`, or the −
side if the third axis has arms in both directions. `outerSides(of:)` collects, per arm, the
sides of its gussets and corner panels; `screwSides(for:)` drops them from the preference order.
The existing rule for a second screw only uses the opposite face if it is still a candidate, so it
follows without change.

### Screws: an offset across the face
`ScrewPlacement` gets an `offset` across the face (along the axis that is neither the socket's
nor the face's), 0 by default. The layout sets it to the slot's center for placements on a
slotted face, and `Socket` adds it when placing the hole. The side and position rules stay
unchanged.
- [Switching from an extension to a corner silently drops the slots] → The customizer hides the
  slot parameters on corners, so what is shown matches what is built.
- [Parameter keys: the same switch name appears for different axes] → Intended: "Panel slot on +Z"
  keeps its value when the extension changes from X to Y.
