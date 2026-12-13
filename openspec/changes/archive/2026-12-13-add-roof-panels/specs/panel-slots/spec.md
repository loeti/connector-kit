## ADDED Requirements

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
A rafter screw on a face with a gable slot SHALL be centered in the slot, like a screw on any
slotted face, because the screw head must sit between the slot walls.

#### Scenario: Rafter screw with gable panel
- **WHEN** a gable ridge connector has one screw per arm and a gable panel on −Y with the default
  panel
- **THEN** each rafter screw lies 13.5 − 2.4 − 13.7 / 2 = 4.25 from the rafter axis towards −Y
