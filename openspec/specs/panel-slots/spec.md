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
A screw hole on a face that carries a slot SHALL be centered in the slot across the face, at the
same position along the socket as without the slot, because the screw is driven through the slot
before the panel goes in and its countersink must stay clear of the slot walls.

#### Scenario: Screw on a slotted face
- **WHEN** a connector has arms −Y and +Y with the default sizes, M3 screws, one screw per arm and
  a slot on +Z
- **THEN** each socket's screw hole on +Z is centered at x = 13.5 − 2.4 − 13.7 / 2 = 4.25 instead
  of x = 0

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
