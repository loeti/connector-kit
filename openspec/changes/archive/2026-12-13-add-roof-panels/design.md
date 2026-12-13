# Design

## Context

`add-roof-connectors` builds each rafter socket as a `Socket` along ±X rotated about Y; in the
socket's own frame, local +Z is the roof's outer side for every rafter (ridge +X: `.maxX` rotated
+pitch; ridge −X: `.minX` rotated −pitch; eave: `.minX` rotated +pitch). Ridge and eave beam
sockets stay axis-aligned, so the eave connector can stand on a corner shoe or saddle. `PanelSlot`
draws a slot on an axis-aligned face with a flush edge and a length along the socket. Panel sizing
(`panelThickness`, `panelSlotDepth`, clearance) lives in `ConnectorLayout+PanelSlots`.

## Goals / Non-Goals

**Goals:**
- Roof panel slots and gable panel slots on ridge and eave rafter sockets, reusing `PanelSlot` and
  the panel sizing rules.
- Roof panel and gable panel sizes in the cut-length report.
- "Box with roof" preview with skin and gable walls.

**Non-Goals:**
- Tilting the beams into the roof plane, so a beam face would hold the panel's lower and upper
  edges: a tilted square beam socket reaches below the hub (to 13.5 · √2 = 19.1) and collides with
  the box corner under a corner shoe.
- A ridge cap over the gap between the two roof panels along the ridge, gutters, a roof overhang.
- A tie beam under the gable panel (collides with the rafter socket at shallow pitches).
- Openings in the panels (vents, doors); a vent is two rafter pairs with a hinged panel, later.

## Decisions

### Build the slots in the socket's frame, rotate with it
For a rafter built along a local axis, a roof panel slot is
`PanelSlot(face: .minY or .maxY, flushEdge: .maxZ, length: start…stop + depth, …)` and a gable
slot is `PanelSlot(face: .minZ, flushEdge: gable side, length: stop…stop + depth, …)`, then both
rotate about Y together with the socket. The same code serves ridge and eave rafters; no rotated
variant of `PanelSlot` is needed. On the ridge, the walls of the two gable slots reach past the
center plane and join below the hub; the union handles it. On a steep ridge they reach under the
other rafter, and its cavity, subtracted after the union, cuts them there.

Socket outline and slots are rotated together, as one shape: rotated separately, the faces where
the walls stand on the socket stop coinciding by rounding, and a wall comes loose (seen at 15° and
60°).

### Roof panel slots where a beam arm is
A rafter socket gets a roof panel slot on its −Y or +Y face exactly when the connector has a beam
arm on that side, the same rule as a panel between two perpendicular box arms: the panel lies
between rafter and beam. A gable connector (one beam arm) gets one slot per rafter, an
intermediate one (two beam arms) two.

### Start the roof slot and panel clear of the beam socket
In the plane of a rafter (coordinates s along the rafter from the hub center, n along the outer
side), the beam socket's square outline (±hub/2) blocks the near end of the slot's and the panel's
strips. A slot starts at the largest s of that square within the slot's n range (outer wall to
inner wall), at least at the rafter's stop; the panel ends half the clearance past the largest s
within its own n range. Computed from the four corners and the strip's edge crossings, this holds
for every pitch and socket size. Default socket, slot and panel:

| Pitch | Slot start eave / ridge | Panel end eave / ridge |
|---|---|---|
| 15° | 16.5 / 15.3 | 16.6 / 14.7 |
| 30° | 18.4 / 18.4 | 18.5 / 17.1 |
| 45° | 19.1 / 19.1 | 19.2 / 19.2 |
| 60° | 18.4 / 23.4 | 17.1 / 23.5 |

The slot then runs to the socket end, so it is 20.1 long at 30° instead of 25.
*Alternative:* start every slot at a fixed distance. Rejected: at 60° the slot's inner wall at the
stop reaches into the eave beam's cavity.

### Share the panel sizing
Move `panelThickness` and `panelSlotDepth` (default, cap, override) into a small shared rule type
used by both `ConnectorLayout` and `RoofLayout`, so box and roof slots can't drift apart. One
panel thickness serves roof and gable panels.
*Alternative:* duplicate the two formulas in `RoofLayout`. Rejected: the rules are spec'd once.

### Explicit gable side instead of deriving it from the beam arms
Deriving "the side without a beam arm" fails for an eave connector without eave beam arms and would
hide the 180° turn needed for the opposite eave. An explicit −Y/+Y choice is one parameter and works
for every arm combination. It is the same value as the corner shoe's gable side; the customizer
asks once for an eave connector with a corner shoe.

### Gable panel on feet
The gable slots are open at the bottom, so on its own the gable panel would stand on the box and
stay there when the roof is lifted off. Each eave connector with a gable panel therefore has a
foot: a plate as thick as the socket wall on the hub's underside plane, the socket depth long
towards the rafter and as wide as the gable slot. The panel's lower corners stand on the feet,
half the clearance above them, so the panel is held from below and the slots hold it sideways.
On a corner shoe the foot lies on the top of the box corner's socket along X, which is flush with
the corner's top; the 2.5 between the corners' top and the box's end stock top would also fit it.
The panel's base lies 2.4 + 0.1 = 2.5 above the corners' top, so its height and vertical edges are
2.5 shorter.
*Alternatives:* a screw through the inner slot wall needs a screw into every panel; a tie beam
under the panel collides with the rafter at shallow pitches.

### Gable slot above the hub's underside
Near the hub the gable slot's walls reach below the hub's underside (at 30°: 13.5 · sin 30° −
24.5 · cos 30° = −14.5), into the box corner under a corner shoe. On an eave connector the rafter
outline with its slots is cut at the hub's underside plane.

### Gable panel against the corner shoe
The corner shoe's gable wall and collar lie outside the box end, the panel inside it, so they don't
meet; the panel's vertical edges stay half the clearance inside the eave hub.

### Panel shapes only in the report
The roof panel's length and the gable pentagon are computed from W, pitch, hub, outer size and
clearance in the roof report; the reference geometry only shows pieces along the slots, because
the full panels need the box width, which the printed parts don't depend on.

## Risks / Trade-offs

- **Ridge gap:** the two roof panels end short of the ridge beam, leaving an open strip along the
  ridge between the connectors; a ridge cap is a later change.
- **Panels held only at the connectors:** like all panel slots, panels rest in short slots at the
  ridge and eaves; between them their edges are free along the rafters, 2.5 from the stock.
- **Thick default panel:** the shared default thickness, half the socket size (13.5), is heavy for
  a roof; the user sets a custom thickness.
- **Screws in the gable slot:** with thin panels the slot can be narrower than the screw head (as
  for box slots); not solved here.
- **Four eave variants:** two with the gable on −Y, two on +Y; the README must explain which to
  print.
