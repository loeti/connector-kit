# cut-lengths Specification

## Purpose
Makes stock cut lengths easy to work out: every connector states where the stock ends, so the
length of each piece follows from the frame dimensions with a simple deduction.

## Requirements

### Requirement: Frame dimensions are measured over the connectors
Frame dimensions SHALL be stated over the outside of the connectors, because that is the size the
user plans with; stock lengths are derived from them.

#### Scenario: Box planned by its outer size
- **WHEN** a user plans a box of 1000 × 600 × 500
- **THEN** 1000, 600 and 500 are the dimensions over the outside of the corner connectors

### Requirement: Stop distance
For each arm, the stop distance SHALL be the distance from the connector's center to the end of
the inserted stock: half the hub size where the stock stops at the hub. Stock that passes through
has no stop distance.

#### Scenario: Hub stop
- **WHEN** a connector with a 27 hub has arms on more than one axis
- **THEN** the stop distance of each arm is 13.5

### Requirement: Deductions within the cutting tolerance count as zero
A deduction smaller than the cutting tolerance of 1 SHALL count as zero for cut lengths, because
wooden stock is not cut more accurately than that. This applies to the stop lip of a straight
connector, so an extension adds no length.

#### Scenario: Stop lip
- **WHEN** a connector has only the arms −Y and +Y with the 1 thick stop lip
- **THEN** the stop distance used for cut lengths is 0, although the lip is 0.5 on each side

### Requirement: Outer offset
For each arm whose opposite direction has no arm, the outer offset SHALL be the distance from the
connector's outer face on the opposite side to the end of the stock in that arm, which is the hub
size, so a frame can be measured over the outside of its connectors.

#### Scenario: Corner
- **WHEN** a three-way corner has a 27 hub
- **THEN** the outer offset of each arm is 27

### Requirement: Cut length from frame dimensions
A stock between two connectors SHALL be cut to the frame dimension minus the deduction at each end:
the outer offset at a connector the dimension is measured over, and the stop distance at a
connector the dimension is measured to the center of (such as a tee within a side). The deduction SHALL NOT depend on the
clearance, the screws or the gussets.

#### Scenario: Box of 1000 × 600 × 500 with three-way corners
- **WHEN** a box measuring 1000 × 600 × 500 over the outside of its eight corners is built from
  22 mm stock with the default 27 hub
- **THEN** its stocks are cut to 4 × 946, 4 × 546 and 4 × 446, because each stock loses 2 × 27

#### Scenario: Tee in the middle of a side
- **WHEN** a side of 1000 over the outside of its corners has a tee whose center is at 500
- **THEN** both stocks of that side are cut to 500 − 27 − 13.5 = 459.5

#### Scenario: Extension
- **WHEN** a length of 2000 is made from two stocks joined by an extension
- **THEN** each stock is cut to 1000

#### Scenario: Clearance changes
- **WHEN** the clearance changes from 0.2 to 0.4 and the outer size stays 27
- **THEN** the stop distance and outer offset stay 13.5 and 27

### Requirement: Larger hub when the minimum wall applies
When the minimum wall thickness makes a socket larger than the requested outer size, the stop
distance and the outer offset SHALL follow the actual hub size, not the requested one.

#### Scenario: 25 mm stock in a 27 outer size
- **WHEN** 25 mm stock is used with an outer size of 27 and the wall grows to 1.2
- **THEN** the hub is 27.6, the stop distance is 13.8 and the outer offset is 27.6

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

### Requirement: Roof panel size
A roof panel SHALL be cut, across the rafters, like the ridge and eave beams between its two
rafter pairs, and along the rafters to the distance between the eave and ridge hub centers along
the rafter, (W/2 − hub/2) / cos α, minus its ends at the eave and the ridge, so the panel can be
cut before the roof is assembled.

#### Scenario: Box 600 wide, pitch 30°
- **WHEN** the roof panels are cut for a box 600 wide with a 30° pitch and the default socket and
  panel
- **THEN** each panel is 330.8 − 18.5 − 17.1 = 295.1 long along the rafters

#### Scenario: Panel between a gable and the middle
- **WHEN** a box 800 long has rafter pairs at both box ends on corner shoes and one in the middle
- **THEN** each roof panel is cut 400 − 27 − 13.5 = 359.5 across the rafters, like the beams there

### Requirement: Gable panel size from the box width
For a box of width W and a roof pitch α, with c = half the outer size plus half the clearance and
f = the socket wall plus half the clearance (the base on the feet), the gable panel SHALL measure
W − 2 · hub − clearance across its base, its vertical edges
hub/2 + (hub/2 + clearance/2) · tan α − c / cos α − f, and its height from the base to the apex
(W/2 − hub/2) · tan α − c / cos α + hub/2 − f, so the panel can be cut before the roof is
assembled.

#### Scenario: Box 600 wide, pitch 30°
- **WHEN** the gable panel is cut for a box 600 wide with a 30° pitch and the default socket
- **THEN** its base is 545.8, its vertical edges 5.6 − 2.5 = 3.1 and its height 163.2 − 2.5 = 160.7

#### Scenario: Box 600 wide, pitch 45°
- **WHEN** the same box gets a 45° roof
- **THEN** the base stays 545.8, the vertical edges are 5.4 and the height is 278.3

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
