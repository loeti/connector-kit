## ADDED Requirements

### Requirement: Rafter cut length from the box width
For a gable roof whose eave connectors sit with their saddles on a box of width W, measured over
the outside of the box, a rafter SHALL be cut to (W/2 − half the hub size) / cos(pitch) minus the
eave stop distance and the ridge stop distance, because the eave connector's center lies above the
box's side stock, half a hub inside the box's outer face, and the rafter axis runs through the
centers of both connectors.

#### Scenario: Box 600 wide, pitch 30°
- **WHEN** a roof with a 30° pitch sits on a box 600 wide with the default socket
- **THEN** the rafters are cut to 286.5 / cos 30° − 13.5 − 13.5 = 303.8

#### Scenario: Box 600 wide, pitch 60°
- **WHEN** the same box gets a roof with a 60° pitch
- **THEN** the rafters are cut to 286.5 / cos 60° − 13.5 − 23.4 = 536.1

### Requirement: Ridge height from the box width
The height of the ridge connector's center above the eave connector's center SHALL be
(W/2 − half the hub size) · tan(pitch), and the roof SHALL rise that height plus one hub size above
the top of the box's corner connectors, because every eave connector's hub stands on that height,
so the user knows the roof's height before building it.

#### Scenario: Box 600 wide, pitch 30°
- **WHEN** a roof with a 30° pitch sits on a box 600 wide
- **THEN** the ridge center is 286.5 · tan 30° = 165.4 above the eave centers and the roof rises
  165.4 + 27 = 192.4 above the top of the box's corner connectors

### Requirement: Ridge and eave beams are cut like box stock
Ridge and eave beams SHALL follow the box rules for stop distance and outer offset, because their
sockets are box sockets along Y: measured over the outside of the gable connectors, each beam
loses one hub size at each end. With the gables on corner shoes, the roof is as long as the box.

#### Scenario: Roof 1000 long
- **WHEN** a roof measures 1000 over the outside of its gable ridge connectors, each with one
  ridge beam arm
- **THEN** the ridge beam is cut to 1000 − 2 × 27 = 946
