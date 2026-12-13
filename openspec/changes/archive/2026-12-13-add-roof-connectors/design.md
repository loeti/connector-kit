# Design

## Context

Box connectors are built by `ConnectorLayout` from an `ArmSet` of the six axis directions; hub,
sockets, gussets, screws and panel slots all assume arms along axes. Roof connectors need rafters
at an arbitrary pitch in the XZ plane, next to beams along Y. `Socket` already builds a socket
along a `DirectionalAxis` and keeps `outline` and `negativeBody` apart, so it can be built along
+X and rotated about Y as a whole, screw holes included.

## Goals / Non-Goals

**Goals:**
- Ridge and eave connectors for any pitch from 15° to 60°, sharing stock, wall, clearance and screw
  rules with the box connectors.
- A removable roof: the saddle locates it on the box, the saddle screw optionally fixes it.
- Cut lengths of rafters and beams from the box width and the pitch.
- Box connectors and their tests unchanged.

**Non-Goals:**
- Gable wall (follow-up change `add-gable-panel`).
- Eave overhang: a rafter running past the eave connector would run into the box's top stock under
  the saddle (at 30°, its cavity reaches 19 below the hub center over the stock's outer edge, the
  stock top is at 13.5); it needs the saddle moved inwards and a rule of its own.
- Hinged ridge or eave (the earlier "Gelenk" idea); possible later as a variant.
- Gussets, pass-through and panel slots on roof connectors.
- A tie beam between the eave connectors: at the same Y as the rafter it collides with the rafter
  socket at shallow pitches.

## Decisions

### Separate roof layout instead of generalizing `ConnectorLayout`
A `RoofConnectorConfiguration` (type ridge or eave, socket spec, pitch, beam arms, saddle, saddle
depth, saddle screw, screw and screws per arm) and a `RoofLayout` that computes sockets, hub,
saddle and screws. A `RoofConnector: Geometry3D` unions all outlines and subtracts all negatives,
like `Connector`.
*Alternative:* arbitrary arm directions in `ArmSet`/`ConnectorLayout`. Rejected: gussets, panel
slots, pass-through and screw preferences are all defined over axis directions; generalizing them
risks the box connectors for a feature that needs none of them.

### Rafter socket = `Socket` along +X, rotated about Y
The ridge's +X rafter is `Socket(direction: .maxX, …)` rotated by `pitch` about Y (downwards); the
−X rafter is its mirror. The eave rafter is built along −X and rotated upwards. Rotation keeps the
Y faces and turns the Z faces into the roof plane, so screw placements on `.minZ` become the
rafter's underside.
Solid back to the center: the outline is a socket from `start: 0` with depth `stop + depth`, the
negative a socket from `start: stop` with depth `depth`. The hub is the box `Hub` (beam stop)
united with these necks; the necks always stay inside the hub at the center plane.

### Ridge stop distance `max(hub / 2, outer / 2 · tan(pitch))`
At that distance the lower outer edge of each rafter socket lies at x ≥ 0, so the two sockets never
overlap. The +X cavity also never cuts the −X neck: its lower corner lies at least
`hub/2 · sin(2·pitch)` along the other rafter, never past the other rafter's stop (they touch at
45°). Numbers: 13.5 up to 45°, 23.4 at 60°.

### Eave supports at one height
`EaveSupport` is `.none`, `.saddle(SaddleOptions)` or `.cornerShoe(CornerShoeOptions)`. Every
support puts the eave hub's underside at the height of the corners' top (stock center + hub/2): a
corner shoe stands on the corner's flat top (the top corner's gusset lies flush there, and its
screws avoid that side), and the saddle gets a solid spacer of hub/2 − stock/2 = 2.5 between hub and
channel ceiling, because it rests on the stock's top face. Then gables on corners and intermediate
pairs on saddles line up, and the roof height is the ridge height plus one hub.
`CornerShoe` draws two walls half the clearance outside the corner's +X face and its gable-side
face. They hang only under the hub and the eave beam socket: under the rising rafter there is no
material to hold them. The walls stand half the clearance off the corner, so a collar, twice as high
as the wall is thick so it isn't a weak spot, bridges from the hub's faces to the walls above the corner's top.
*Alternatives:* a shoe inside the corner would be flush but collides with the corner's gusset and
sockets; a pin in the corner was rejected as hard to lift off; a gable outside the box sticks out.

### Saddle as its own component
`Saddle(length:, innerWidth:, wallThickness:, depth:)` draws two walls below z = −hub/2, centered
on x = 0, open at the bottom, over the connector's Y extent (`ArmSet`-like extent along Y: hub ±
beam sockets). Saddle screw: `ScrewHole` rotated to point along −X through the +X wall at mid
depth, so the existing countersink rule applies.

### Customizer: connector type, roof parameters behind conditions
`ConnectorParameters` gets `connectorType` (box, ridge, eave). Box parameters are read only for
the box type, roof parameters only for ridge and eave, with the same `@Parameter` patterns already
used. The roof report extends `CutLengthReport` or gets its own `RoofCutLengthReport`; the box
width is a parameter used only in the description.

## Risks / Trade-offs

- **Overhangs while printing:** rafter sockets at a pitch are printed at an angle; at 15° their
  underside is a 15° overhang. Printing on the side face (Y) avoids it; the README notes the print
  orientation.
- **Saddle fit:** 0.2 clearance over wooden stock is snug; swelling wood may jam the roof. The
  clearance parameter covers it.
- **Corner shoe protrudes:** its walls stand 2.5 outside the box's faces at the top corners, over
  the shoe depth only.
- **Gable inset with saddles:** a gable on saddles sits at least 65.5 from the box end; the corner
  shoe avoids this.
- **One part for both eaves:** relies on the eave connector being symmetric in Y; a later
  asymmetric feature (for example the gable panel on one side) has to state its side explicitly.
