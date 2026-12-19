# panel-slots Specification

## Purpose
Panel slots let a connector hold panels: two parallel walls on an outer socket face form a slot a
panel slides into, lengthwise along the stock of a straight connector, or as an infill in the
corner between two perpendicular arms.

## Requirements

### Requirement: Panel slots only on straight connectors with arms
A connector SHALL carry slots on requested side faces only if all its arms lie on one axis and it
has at least one arm, because only then does a panel run along a single stock. On any other
connector (corner, tee, reducing sleeve) the requested faces SHALL be ignored and the connector is
built as without them; corners and tees hold panels between their arms instead.

#### Scenario: Extension
- **WHEN** a connector has arms −Y and +Y and a slot on +Z
- **THEN** it carries the slot

#### Scenario: Adapter with stop
- **WHEN** a connector has only the arm +X and a slot on +Z
- **THEN** it carries the slot

#### Scenario: Corner
- **WHEN** a connector has arms +X, +Y and +Z and a slot on +Z
- **THEN** it has the same volume as the same connector without the slot

#### Scenario: Reducing sleeve
- **WHEN** a connector has no arms, pass-through X and a slot on +Z
- **THEN** it has the same volume as the same connector without the slot

### Requirement: Slots on the side faces
A slot SHALL only be placed on one of the four side faces parallel to the stock axis, at most one
slot per face, because the end faces are where the stock goes in. A slot requested on a face across
the stock axis SHALL be ignored.

#### Scenario: Slot on an end face
- **WHEN** a connector has arms −X and +X and a slot on +X
- **THEN** it has the same volume as the same connector without the slot

#### Scenario: Four slots
- **WHEN** a connector has arms −X and +X and slots on +Y, −Y, +Z and −Z
- **THEN** it carries four slots

### Requirement: Slot runs along the whole connector
A slot SHALL run parallel to the stock axis over the whole length of the connector, including the
stop lip, so the panel rests on one straight support.

#### Scenario: Extension length
- **WHEN** a connector has arms −Y and +Y, a socket depth of 25, a 1 thick stop lip and a slot on +Z
- **THEN** the slot walls run from y = −25.5 to y = 25.5, 51 long

#### Scenario: Adapter length
- **WHEN** a connector has only the arm +X, a socket depth of 25, a 1 thick stop lip and a slot on +Z
- **THEN** the slot walls run from x = −0.5 to x = 25.5, 26 long

### Requirement: Slot sizing
A slot SHALL be as wide as the panel thickness plus the clearance, so the panel fits like the stock
fits its socket. Each of its two walls SHALL be as thick as the socket wall, so it follows the same
wall rule and minimum thickness. The walls SHALL be as tall as the slot depth, measured from the
face.

#### Scenario: Default slot
- **WHEN** 22 mm stock sits in a socket with an outer size of 27 and 0.2 clearance, with panel
  thickness 13.5 and slot depth 11
- **THEN** the slot is 13.7 wide, each wall is 2.4 thick and 11 tall, and the slot is
  2.4 + 13.7 + 2.4 = 18.5 wide over both walls

#### Scenario: Wall at the minimum
- **WHEN** 25 mm stock sits in a socket with an outer size of 27, a minimum wall of 1.2 and 0.2
  clearance
- **THEN** the socket wall is 1.2 and so is each slot wall

### Requirement: Default panel thickness and slot depth
Unless set otherwise, the panel thickness SHALL be half the socket's outer size, and the slot depth
SHALL be half the stock size, because these proportions look balanced on the socket and hold the
panel firmly.

#### Scenario: Defaults for 22 mm stock
- **WHEN** 22 mm stock sits in a socket with an outer size of 27
- **THEN** the default panel thickness is 13.5 and the default slot depth is 11

### Requirement: Panel thickness is capped at the stock size
The panel thickness SHALL be at most the stock size. A larger value SHALL be treated as the stock
size, because then the slot is exactly as wide as the face (stock size + clearance + two walls =
outer size) and a wider slot would overhang the face.

#### Scenario: Maximum panel
- **WHEN** 22 mm stock sits in a socket with an outer size of 27 and 0.2 clearance, and the panel
  thickness is 22
- **THEN** the slot is 2.4 + 22.2 + 2.4 = 27 wide over both walls, and both walls are flush with
  the edges of the face

#### Scenario: Oversized panel
- **WHEN** the panel thickness is set to 30 for 22 mm stock
- **THEN** the connector is the same as with a panel thickness of 22

### Requirement: Outside edge of a slot
Each slot's outer wall SHALL be flush with the outside edge of its face. If exactly one other
slot sits on a neighbouring face, the outside edge faces away from it, so the two panels form a
box corner with the stock inside. Otherwise it is the edge in the positive direction across the
face, so opposite slots line up as one wall. No edge choice can cause an overlap, because each
slot stays outside its own face.

#### Scenario: Slot on +Z of an extension along Y
- **WHEN** a connector has arms −Y and +Y, a socket with an outer size of 27, 0.2 clearance,
  panel thickness 13.5, slot depth 11 and a slot on +Z
- **THEN** the slot is flush with the +X face: its walls span x = 11.1 … 13.5 and x = −5 … −2.6,
  from z = 13.5 to z = 24.5, and the connector measures 27 × 51 × 38

#### Scenario: Slot on +Z of an adapter along X
- **WHEN** a connector has only the arm +X with the same sizes and a slot on +Z
- **THEN** the slot is flush with the +Y face: its walls span y = 11.1 … 13.5 and y = −5 … −2.6

#### Scenario: Box corner on +Y and +Z
- **WHEN** a connector has arms −X and +X with the same sizes and slots on +Y and +Z
- **THEN** the +Y slot is flush with the −Z face (walls z = −13.5 … −11.1 and 2.6 … 5) and the
  +Z slot is flush with the −Y face (walls y = −13.5 … −11.1 and 2.6 … 5)

#### Scenario: Box corner on −Y and −Z
- **WHEN** a connector has arms −X and +X with the same sizes and slots on −Y and −Z
- **THEN** the −Y slot is flush with the +Z face and the −Z slot is flush with the +Y face

#### Scenario: Opposite slots form one wall
- **WHEN** a connector has arms −X and +X with the same sizes and slots on +Z and −Z
- **THEN** both slots are flush with the +Y face

#### Scenario: Slot between two neighbours
- **WHEN** a connector has arms −X and +X with the same sizes and slots on +Y, +Z and −Y
- **THEN** the +Z slot is flush with the +Y face, and the +Y and −Y slots are both flush with the
  −Z face

#### Scenario: Four maximum slots stay one piece
- **WHEN** a connector has arms −X and +X, 22 mm stock, an outer size of 27, 0.2 clearance, panel
  thickness 22, slot depth 11, no screws and slots on all four side faces
- **THEN** the slots don't overlap each other or the socket, the connector is one piece, and it is
  4 × 2 × 2.4 × 11 × 51 = 10771.2 larger in volume than without slots

### Requirement: Screws in a slot
A screw hole on a face that carries a slot SHALL be centered on the wider of the face's two parts,
at the same position along the socket as without the slot: the slot, or the free part from the
slot's inner wall to the opposite edge; the slot on a tie. A screw in the slot is driven before the
panel goes in, but a thin panel's slot is too narrow for its countersink, while the free part then
has room.

#### Scenario: Screw on a slotted face
- **WHEN** a connector has arms −Y and +Y with the default sizes, M3 screws, one screw per arm and
  a slot on +Z
- **THEN** the slot (13.7) is wider than the free part (27 − 2 × 2.4 − 13.7 = 8.5), so each
  socket's screw hole on +Z is centered in the slot at x = 13.5 − 2.4 − 13.7 / 2 = 4.25 instead of
  x = 0

#### Scenario: Screw beside a thin panel's slot
- **WHEN** the same connector's panel on +Z is 4 thick, so its slot is 4.2 wide
- **THEN** the free part (27 − 2 × 2.4 − 4.2 = 18) is wider, so each screw hole on +Z is centered
  on it at x = −(2.4 + 4.2 / 2) = −4.5

#### Scenario: Screw on a face without a slot
- **WHEN** the same connector has two screws per arm, so the second one goes on −Z
- **THEN** the screw holes on −Z stay centered at x = 0

### Requirement: Inserted panel for reference
For display and fit checks, each slot SHALL be able to show its panel as reference geometry that
isn't printed, the same way the inserted stock is shown. The panel is as thick as the resolved
panel thickness, centered in the slot with half the clearance on each side, stands on the face,
and continues beyond the connector on each side that has an arm, like the stock does.

#### Scenario: Panel in the slot of an extension
- **WHEN** a connector has arms −Y and +Y, 22 mm stock, an outer size of 27, 0.2 clearance, the
  default panel and a slot on +Z, and the panel is shown 50 long beyond the stop lip and 50 tall
- **THEN** the panel spans x = −2.5 … 11, y = −50.5 … 50.5 and z = 13.5 … 63.5, and it doesn't
  overlap the connector

#### Scenario: Panel of an adapter
- **WHEN** a connector has only the arm +X with the same sizes and a slot on +Z, and the panel is
  shown 50 long beyond the stop lip
- **THEN** the panel ends at the stop lip on the side without an arm: it spans x = −0.5 … 50.5

### Requirement: Panels between perpendicular arms
A connector SHALL be able to hold a panel in the corner between two perpendicular arms, lying in
the plane of both arms, for frames with an infill and for box sides. Each of the two arms gets a
slot on its face towards the other arm, from the hub face to the socket end, sized like any other
slot. Any pair of perpendicular arms can hold one, also if the third axis has arms in both
directions, because the sockets along the third axis stay within the hub's width.

#### Scenario: Corner with two stocks
- **WHEN** a connector has arms +X and +Y, 22 mm stock, an outer size of 27, 0.2 clearance, the
  default panel and a panel between +X and +Y
- **THEN** the +X arm has a slot on its +Y face from x = 13.5 to 38.5, the +Y arm has a slot on its
  +X face from y = 13.5 to 38.5, and both stand 11 out of their faces

#### Scenario: Tee with two panels
- **WHEN** a connector has arms −X, +X and +Y with panels between −X and +Y and between +X and +Y
- **THEN** the −X and +X arms each have a slot on their +Y face, and the +Y arm has slots on its −X
  and +X faces

#### Scenario: Arms in both directions across
- **WHEN** a connector has arms +X, +Y, +Z and −Z and a panel between +X and +Y
- **THEN** the +X and +Y arms each have a slot towards the other, flush with −Z

### Requirement: Corner panels sit flush with the outer side
Both slots of a panel between two arms SHALL be flush with the same side along the third axis: the
outer side where the gusset sits (the − side, or the + side if only the − side has an arm), or the
− side if that axis has arms in both directions. Their walls meet as one L-shaped slot in the
corner, and the panel lies flat with the frame's outside. Where the pair has a gusset, it takes the
place of the outer walls.

#### Scenario: Corner flush with the bottom
- **WHEN** a connector has arms +X and +Y with the default sizes and a panel between them
- **THEN** both slots have their walls at z = −13.5 … −11.1 and z = 2.6 … 5, the connector still
  measures 52 × 52 × 27, and where the slots overlap in the corner they form one slot

#### Scenario: Arms in all six directions
- **WHEN** a connector has arms in all six directions, panels between +X and +Y and between −Y and
  +Z, and gussets on
- **THEN** the first panel's slots are flush with −Z and the second's with −X, both keep their
  outer walls, and the connector has no gussets

#### Scenario: Corner with an arm below
- **WHEN** a connector has arms +X, +Y and −Z with the default sizes and a panel between +X and +Y
- **THEN** both slots have their walls at z = 11.1 … 13.5 and z = −5 … −2.6

### Requirement: Panel size between arms
A panel between two arms SHALL reach to the faces of the sockets it rests against, which lie where
the stock ends at the hub. So, measured over the connectors, each edge of the panel is cut to the
same length as the stock along that edge, and no other number is needed to build a frame with an
infill.

#### Scenario: Frame with an infill
- **WHEN** a frame of 1000 × 600 is built from four corners with arms +X and +Y each holding a
  panel, with the default sizes
- **THEN** the stocks are cut to 946 and 546, and so is the panel: 946 × 546

#### Scenario: Inserted panel in a corner
- **WHEN** a connector has arms +X and +Y with the default sizes and a panel between them, shown 50
  beyond the hub
- **THEN** the panel spans x = 13.5 … 63.5, y = 13.5 … 63.5 and z = −11 … 2.5, and doesn't
  overlap the connector

### Requirement: Roof panel slots on rafters
A ridge or eave connector with roof panels SHALL carry a panel slot on each −Y or +Y face of its
rafter sockets that faces a beam arm, with its outer wall flush with the roof's outer side, because
the roof panel lies in the roof plane between rafter and beam, like a box panel between two arms.
The slot SHALL follow the slot sizing, default and thickness cap of panel slots.

#### Scenario: Intermediate eave connector at 30°
- **WHEN** an eave connector with both eave beam arms, a 30° pitch and roof panels has the default
  socket and panel
- **THEN** its rafter socket carries a 13.7 wide slot on both its −Y and +Y faces, with 2.4 walls
  standing 11 out of the face, the outer wall at 11.1 … 13.5 from the rafter axis on the roof's
  outer side

#### Scenario: Gable ridge connector
- **WHEN** a ridge connector has one ridge beam arm, towards +Y, and roof panels
- **THEN** each of its two rafter sockets carries a roof panel slot on its +Y face only

### Requirement: Roof panel slot start
A roof panel slot SHALL start where its walls clear the beam socket's outline, and no closer to the
hub than the rafter's stop, and run to the socket end; the roof panel SHALL end half the clearance
past the beam socket's outline, because the beams stay axis-aligned and their sockets cross the
roof plane near the hub.

#### Scenario: Slot and panel ends at 30°
- **WHEN** an eave and a ridge connector at 30° have roof panels with the default socket and panel
- **THEN** the slots start 18.4 from the hub center along the rafter and end at 38.5, the panel
  ends 18.5 from the eave hub center and 17.1 from the ridge hub center, and neither slots nor
  panel overlap the beam stock

#### Scenario: Steep roof
- **WHEN** an eave connector at 60° has roof panels
- **THEN** its slots start 18.4 from the hub center, past the rafter's stop at 13.5, and stay out
  of the eave beam's cavity

### Requirement: Gable panel slots on rafters
A ridge or eave connector with a gable panel SHALL carry a panel slot on the underside of each of
its rafter sockets, running along the socket from the rafter's stop to the socket end, because the
gable panel lies in the vertical plane of the rafters and its sloped edges slide into the rafter
sockets from below. The slot SHALL follow the slot sizing, default and thickness cap of panel
slots.

#### Scenario: Gable ridge connector at 30°
- **WHEN** a ridge connector with a 30° pitch has a gable panel with the default socket and panel
- **THEN** each rafter socket carries a slot 13.7 wide with 2.4 walls standing 11 out of its
  underside, from 13.5 to 38.5 along the rafter

#### Scenario: Steep ridge
- **WHEN** a ridge connector at 60° has a gable panel
- **THEN** each gable slot's walls reach under the other rafter, where that rafter's cavity cuts
  them, and stay out of the beam cavities and their own rafter's cavity

### Requirement: Gable side
The gable side SHALL be chosen as −Y or +Y, and each gable slot's outer wall SHALL be flush with
the rafter socket's edge on that side, because the panel closes the roof from outside and the
eave connector, turned 180° about Z for the opposite eave, swaps its −Y and +Y sides; an explicit
side lets the same rules build all four gable eave connectors. An eave connector on a corner shoe
SHALL use the shoe's gable side.

#### Scenario: Both eaves of one gable
- **WHEN** the gable is at −Y of the roof
- **THEN** the eave connector for the eave at +X has the gable on −Y, and the one for the eave at
  −X is built with the gable on +Y and turned 180° about Z, so both slots end up on the gable's
  outer side

#### Scenario: Gable wall flush with the box end
- **WHEN** the gable eave connectors stand on corner shoes
- **THEN** the gable panel's outer face lies 2.5 inside the plane of the box's end face, and the
  corner shoe's gable wall lies outside that plane

### Requirement: Gable panel feet
An eave connector with a gable panel SHALL have a foot under the panel's lower corner: a plate as
thick as the socket wall on the hub's underside plane, reaching the socket depth from the hub
towards the rafter and as wide as the gable slot, because the gable slots are open at the bottom
and the panel must stand on the roof to lift off with it.

#### Scenario: Foot of the default socket
- **WHEN** an eave connector with the default socket has a gable panel on −Y
- **THEN** its foot lies at x = −38.5 … −13.5, y = −13.5 … 5.0 and z = −13.5 … −11.1, on the top of
  the box corner's socket along X when the connector stands on a corner shoe

### Requirement: Gable slot above the hub's underside
On an eave connector, the gable slots SHALL end at the plane of the hub's underside, because near
the hub their walls would reach into the box corner under a corner shoe.

#### Scenario: Gable eave connector on a corner
- **WHEN** a gable eave connector on a corner shoe at 15°, 30° or 60°, with roof and gable panels,
  stands on a top corner
- **THEN** it doesn't overlap the corner and is one piece

### Requirement: Gable panel shape
The gable panel SHALL be a pentagon: its sloped edges lie in the gable slots, half the clearance
below the rafter sockets' undersides; its base is horizontal, half the clearance above the feet;
and its two vertical edges lie half the clearance inside the eave connectors' hubs, because the
panel's plane passes through the eave hubs and the ridge hub would block a pointed triangle at the
eaves. The apex stays below the ridge hub, so the ridge needs no cut-out.

#### Scenario: Panel stays clear of the connectors
- **WHEN** a gable panel for a box 600 wide with a 30° pitch is placed in its slots on the feet
- **THEN** its base lies 2.4 + 0.1 = 2.5 above the corners' top, it doesn't overlap the ridge
  connector, the eave connectors, the corner shoes or the box's top stock, and its apex is 2.2
  below the ridge hub

### Requirement: Screws in a gable slot
A rafter screw on a face with a gable slot SHALL go on the wider of the face's two parts, like a
screw on any slotted face, because the screw head must sit between the slot walls or on the free
part beside them.

#### Scenario: Rafter screw with gable panel
- **WHEN** a gable ridge connector has one screw per arm and a gable panel on −Y with the default
  panel
- **THEN** each rafter screw lies 13.5 − 2.4 − 13.7 / 2 = 4.25 from the rafter axis towards −Y, in
  the slot

#### Scenario: Rafter screw beside a thin gable panel
- **WHEN** the same connector's gable panel is 4 thick
- **THEN** each rafter screw lies 2.4 + 4.2 / 2 = 4.5 from the rafter axis towards +Y, on the free
  part beside the slot

### Requirement: Panel thickness per panel
Each panel of a box connector SHALL be able to override the shared panel thickness: a side-face
slot by its face, a panel between arms by its arm pair. Without an override a panel uses the shared
thickness. Mixed panels are common, such as a thick floor plate with thinner walls, and each slot
must fit its own panel. An override for a face or pair without a panel SHALL be ignored.

#### Scenario: Thicker floor in a box corner
- **WHEN** a connector has arms +X, +Y and +Z, the default sizes, no gussets, panels between all
  three pairs, and the panel between +X and +Y is 18 thick
- **THEN** the slots of the panel between +X and +Y are 18.2 wide with walls at z = −13.5 … −11.1
  and z = 7.1 … 9.5, and the slots of the panel between +X and +Z are still 13.7 wide with walls
  at y = −13.5 … −11.1 and y = 2.6 … 5

#### Scenario: Thinner wall on a box edge
- **WHEN** a connector has arms −X and +X, the default sizes, slots on +Y and +Z, and the panel on
  +Y is 10 thick
- **THEN** the +Y slot is 10.2 wide with walls at z = −13.5 … −11.1 and z = −0.9 … 1.5, and the
  +Z slot keeps its walls at y = −13.5 … −11.1 and y = 2.6 … 5

#### Scenario: Override next to a custom shared thickness
- **WHEN** a connector has arms +X, +Y and +Z, a shared panel thickness of 10, panels between all
  three pairs, and the panel between +X and +Y is 18 thick
- **THEN** the panel between +X and +Y has 18.2 wide slots and the two other panels have 10.2 wide
  slots

#### Scenario: Override without a panel
- **WHEN** a connector has arms −X and +X, a slot on +Z only, and an override of 10 for +Y
- **THEN** it has the same volume as the same connector without the override

#### Scenario: Override equal to the shared thickness
- **WHEN** a connector has a slot on +Z with an override of 13.5 and the default shared thickness
  of 13.5
- **THEN** it has the same volume as the same connector without the override

### Requirement: Overridden thickness is capped at the stock size
A panel's overridden thickness SHALL be capped at the stock size like the shared thickness, because
a wider slot would overhang the socket face no matter which panel it holds.

#### Scenario: Oversized override
- **WHEN** a connector for 22 mm stock has a slot on +Z whose panel is set to 30 thick
- **THEN** the connector is the same as with that panel set to 22 thick, and the slot is
  2.4 + 22.2 + 2.4 = 27 wide over both walls

### Requirement: Rules use the thickness of their own panel
Every rule that depends on the panel thickness SHALL use the thickness of the panel in question:
slot width, screw position in a slot and the reference panel. The outer wall SHALL stay flush with
the outside, so a different thickness only moves the inner wall and panels of different thickness
still lie flush with the outside of the box.

#### Scenario: Screw in a thinner slot
- **WHEN** a connector has arms −Y and +Y with the default sizes, M3 screws, one screw per arm and
  a slot on +Z whose panel is 12 thick
- **THEN** the slot (12.2) is wider than the free part (27 − 2 × 2.4 − 12.2 = 10), and each
  socket's screw hole on +Z is centered in it at x = 13.5 − 2.4 − 12.2 / 2 = 5.0

#### Scenario: Reference panel of a thicker floor
- **WHEN** a connector has arms +X and +Y with the default sizes and a panel between them that is
  18 thick, shown 50 beyond the hub
- **THEN** the panel spans x = 13.5 … 63.5, y = 13.5 … 63.5 and z = −11 … 7, and doesn't overlap
  the connector

### Requirement: Roof and gable panel thickness
A roof connector SHALL be able to override the shared panel thickness separately for the roof
panels and for the gable panel, because a gable wall is often thinner than the roof skin. Each
override SHALL follow the stock-size cap, and the roof slots, roof slot start, roof panel end and
roof panel length SHALL use the roof panel thickness, while the gable slots, gable foot and rafter
screw offset SHALL use the gable panel thickness.

#### Scenario: Thinner gable panel
- **WHEN** a ridge connector at 30° with the default socket has roof panels, a gable panel on −Y
  that is 8 thick, and one screw per arm
- **THEN** its roof panel slots are 13.7 wide, its gable slots are 8.2 wide, and each rafter screw
  lies on the wider free part (27 − 2 × 2.4 − 8.2 = 14), 2.4 + 8.2 / 2 = 6.5 from the rafter axis
  towards +Y

#### Scenario: Foot of a thinner gable panel
- **WHEN** an eave connector with the default socket has a gable panel on −Y that is 8 thick
- **THEN** its foot lies at y = −13.5 … −0.5, as wide as 2.4 + 8.2 + 2.4 = 13.0

#### Scenario: Roof panel override like a shared thickness
- **WHEN** an eave connector at 30° has roof panels with a roof panel override of 10, and a second
  one has a shared panel thickness of 10 and no override
- **THEN** both have the same roof slot start, roof panel end and roof panel length for a box 600
  wide, and the roof panel lies 1.0 … 11.0 from the rafter axis on the roof's outer side
