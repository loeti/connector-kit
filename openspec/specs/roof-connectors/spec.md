# roof-connectors Specification

## Purpose
Connectors for a removable gable roof on a box: ridge and eave connectors that take the rafters
at the roof pitch and the beams along the box, and rest on the box without screws.

## Requirements

### Requirement: Roof pitch
A roof connector SHALL be built for one roof pitch between 15° and 60°, measured between a rafter
and the horizontal, because the pitch is all the printed parts need to know: the roof width only
changes the rafter length. Below 15° a roof sheds water poorly; above 60° the ridge connector's
stop distance grows quickly and the part gets tall.

#### Scenario: Pitch out of range
- **WHEN** a roof connector is configured with a pitch of 70°
- **THEN** it is rejected as invalid

### Requirement: Roof coordinates
Roof connectors SHALL use the same coordinates as box connectors: the hub centered at the origin,
+Z up, the ridge and eave beams along Y, and the rafters in the XZ plane, because the roof sits on
a box built with the box connectors and both are planned in one frame.

#### Scenario: Rafter direction of a ridge connector
- **WHEN** a ridge connector has a pitch of 30°
- **THEN** its rafters point along (cos 30°, 0, −sin 30°) and (−cos 30°, 0, −sin 30°)

### Requirement: Slanted sockets
A rafter socket SHALL be a regular socket rotated about the Y axis to the rafter direction, with
two of its faces parallel to the roof plane, so square stock goes in with one face up and the
sizing rules of box sockets apply unchanged. Its outline SHALL continue solid back to the hub
center, so the hub backs the whole end of the rafter.

#### Scenario: Socket of a rafter
- **WHEN** a rafter socket is built for 22 mm stock with an outer size of 27
- **THEN** its opening is 22.2 × 22.2 and its walls are 2.4 thick, as in a box socket

### Requirement: Rafters are cut square
A rafter SHALL end square in its socket, and its axis SHALL run through the center of the
connector, because a square cut is easy to make accurately and a straight rafter axis through
both connector centers makes the rafter length a simple calculation.

#### Scenario: Rafter end
- **WHEN** a rafter is inserted into a ridge connector
- **THEN** its end face is perpendicular to the rafter axis

### Requirement: Ridge connector
A ridge connector SHALL have two rafter sockets, one on each side at the pitch, and ridge beam
sockets along −Y and +Y that can each be switched off, because a gable end has the ridge beam on
one side only and an intermediate rafter pair has it on both. The ridge beam stops at the hub like
in a box connector.

#### Scenario: Ridge connector of an intermediate rafter pair at 30°
- **WHEN** a ridge connector has a pitch of 30° and both ridge beam arms, with the default socket
- **THEN** it measures 80.2 × 77 × 44.4: X ±(38.5 · cos 30° + 13.5 · sin 30°), Y ±(13.5 + 25),
  Z from −(38.5 · sin 30° + 13.5 · cos 30°) = −30.9 to 13.5

### Requirement: Ridge stop distance
A rafter in a ridge connector SHALL stop at a distance from the center of the larger of half the
hub size and half the outer size times tan(pitch), because below that distance the two rafter
sockets would cross the center plane and run into each other.

#### Scenario: Shallow and steep pitch
- **WHEN** the default socket is used with a pitch of 30° or of 60°
- **THEN** the rafter stops at 13.5 for 30° (13.5 · tan 30° = 7.8 is smaller) and at
  13.5 · tan 60° = 23.4 for 60°

### Requirement: Eave connector
An eave connector SHALL have one rafter socket rising towards −X at the pitch, stopping at half
the hub size, and eave beam sockets along −Y and +Y that can each be switched off, because the
roof needs an eave beam between rafter pairs and where it extends past the box. The same part
fits both eaves: turned 180° about Z, its rafter rises towards +X.

#### Scenario: Eave connector at 30° with saddle
- **WHEN** an eave connector has a pitch of 30°, both eave beam arms and the saddle with the
  default depth
- **THEN** it measures 53.6 × 77 × 57.9: X from −40.1 to 13.5, Y ±38.5, Z from −27 to
  38.5 · sin 30° + 13.5 · cos 30° = 30.9

### Requirement: Eave support
An eave connector SHALL rest on one of four supports: none, a saddle, a corner shoe or a box corner
joined to it in one part; with any support its hub SHALL stand at the height of the top of the
box's corner connectors, because a roof mixes corner shoes or box corners at the gables with
saddles between them and all its eave connectors must sit at the same height.

#### Scenario: Gable and intermediate eave connectors
- **WHEN** a roof has corner shoes at its gables and saddles at an intermediate rafter pair, on a
  box with the default socket
- **THEN** every eave hub's underside lies 13.5 above the center of the box's top stock

#### Scenario: Gables on box corners
- **WHEN** a roof has eave connectors on box corners at its gables and saddles at an intermediate
  rafter pair, with the default socket
- **THEN** every eave hub's underside lies 13.5 above the center of the box's top stock, at the top
  of the box corners' hubs

### Requirement: Saddle
The saddle SHALL be a bottom-open channel centered under the hub, stock plus clearance wide, with
socket-thick walls, half the stock deep by default and as long as the connector, so it locates the
roof on the box's top stock and lifts off. Its ceiling SHALL lie half the hub minus half the stock
below the hub, solid in between, because the hub stands at the corners' top.

#### Scenario: Saddle of the default socket
- **WHEN** an eave connector with both eave beam arms has a saddle for 22 mm stock
- **THEN** the channel is 22.2 wide, its ceiling 13.5 − 11 = 2.5 below the hub at z = −16, reaching
  down to −27, between walls at x = ±11.1 … ±13.5, and 77 long

#### Scenario: Saddle next to a box corner
- **WHEN** an eave connector with one eave beam arm towards +Y sits on a box whose corner
  connectors have the default 27 hub and 25 sockets
- **THEN** its center is at least 13.5 + 25 + 13.5 + 13.5 = 65.5 from the box end, because the
  saddle can only grip bare stock past the corner connector's socket; a corner shoe puts the gable
  on the corner instead

### Requirement: Corner shoe
The corner shoe SHALL let an eave connector stand centered on the flat top of a box's top corner,
with two socket-thick walls, half the stock size deep by default, half the clearance outside the
corner's +X face and its face on the chosen gable side, because the gable is then flush with the
box's end and the walls keep the roof from sliding outwards while it lifts off. The walls SHALL
hang only under the hub and the eave beam socket, joined to them by a collar above the corner.

#### Scenario: Corner shoe of the default socket
- **WHEN** a gable eave connector with one eave beam arm towards +Y has a corner shoe on the −Y side
- **THEN** its walls lie at x = 13.6 … 16 and y = −16 … −13.6, from z = −13.5 down to −24.5, the
  +X wall reaching to y = 38.5 and the gable wall from x = −13.5, and a collar from the hub's faces
  out to the walls, 2 × 2.4 = 4.8 high above z = −13.5 so the joint isn't a weak spot, joins them to the eave connector in one piece

#### Scenario: Gable flush with the box end
- **WHEN** that eave connector stands on a top corner whose center is 27 below its own
- **THEN** it touches the corner only in the corner's top face, and its rafter's outer face lies in
  the plane of the corner's −Y face

### Requirement: Saddle screw
A saddle SHALL offer an optional screw through its outer wall, centered along the saddle and halfway down
the channel, because the outer wall is the one that can be reached with the roof in place. It is
off by default, so the roof lifts off.

#### Scenario: Screw in the default saddle
- **WHEN** the saddle screw is on for the saddle above
- **THEN** a hole goes horizontally through the wall at x = 11.1 … 13.5, y = 0, z = −16 − 5.5 = −21.5

### Requirement: Screws towards the inside of the roof
Screws in roof connector sockets SHALL sit on the face towards the inside of the roof: the
underside of a rafter, the underside of the ridge beam, and the side of the eave beam towards −X,
because those faces are not seen from outside and are free of other sockets and of the saddle.
The number of screws per arm follows the same parameter as box connectors.

#### Scenario: Eave connector with one screw per arm
- **WHEN** an eave connector has the rafter and both eave beam arms with one screw per arm
- **THEN** the rafter screw is on the rafter's underside and both beam screws are on the −X face

### Requirement: Roof connectors are one printable piece
Every roof connector SHALL be a single connected solid that its inserted stock doesn't overlap,
including the box stock under the saddle and in a box corner, because it is printed in one piece
and must take its stock.

#### Scenario: Ridge connector at 45°
- **WHEN** a ridge connector at 45° and its inserted rafters and ridge beam are intersected
- **THEN** the connector is one piece and the intersection has no volume, although the two rafter
  sockets touch below the hub

#### Scenario: Eave connector on a box corner
- **WHEN** an eave connector at 30° on a box corner with both box stocks and its inserted rafter,
  eave beam and box stock are intersected
- **THEN** the connector is one piece and the intersection has no volume
