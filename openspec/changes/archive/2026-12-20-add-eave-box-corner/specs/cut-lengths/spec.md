## ADDED Requirements

### Requirement: Box corner stock is cut like a box corner's
The post and the box stock of an eave connector on a box corner SHALL be cut like the stock of a
box's top corner, losing one hub size at that end measured over the connectors, because the box
part's sockets start at its hub face like a box corner's.

#### Scenario: Box 500 high
- **WHEN** a box 500 high over its connectors has eave connectors on box corners at its top and
  three-way corners at its bottom, with the default socket
- **THEN** each post is cut to 500 − 2 × 27 = 446, as with box corners at the top

### Requirement: Side wall up to the eave beam
A side wall that reaches up to the eave beam SHALL be cut to H − hub high for a box H high over its
connectors, one hub more than a wall under the box's top stock, and along the eave like the eave
beam, because its top edge lies on the eave beam's underside at the top of the box's hubs.

#### Scenario: Box 500 high
- **WHEN** the side wall of a box 500 high reaches up to the eave beam, with the default socket
- **THEN** it is 500 − 27 = 473 high, against 446 under the box's top stock

### Requirement: Gable panel continued as the box end wall
A gable panel that continues down as the box end wall SHALL keep the gable panel's base width and
be H − hub + f longer in its height and in its vertical edges, for a box H high over its
connectors and f = the socket wall plus half the clearance, because its bottom edge lies on the
lower corners' hub faces, one hub above the box's bottom, like a box panel between arms, and its
gable part starts f above the box's top.

#### Scenario: Box 600 wide and 500 high, pitch 30°
- **WHEN** the gable wall of a box 600 wide and 500 high with a 30° roof continues as the box end
  wall, with the default socket
- **THEN** the panel is 545.8 wide, its vertical edges are 3.1 + 475.5 = 478.6 and its height is
  160.7 + 475.5 = 636.2
