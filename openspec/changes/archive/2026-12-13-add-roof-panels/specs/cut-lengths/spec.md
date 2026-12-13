## ADDED Requirements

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
