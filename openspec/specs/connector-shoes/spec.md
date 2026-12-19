# connector-shoes Specification

## Purpose
Lets a box connector stand on the connector below it, so boxes built with the kit stack without
sliding and still lift off. Shoe walls hang down from the bottom around the lower connector's faces.

## Requirements

### Requirement: Shoe walls on chosen side faces
A box connector SHALL take shoe walls on any of its side faces ±X and ±Y, chosen one by one,
because a box corner needs two neighbouring walls to be held in both directions, while a connector
along a box edge only needs one on the outside. A wall SHALL only go on a side face without an arm
and without a panel slot, because the stock or the panel leaves the connector there and would run
into the wall. A wall on any other face is ignored.

#### Scenario: Box corner
- **WHEN** a connector with arms +X, +Y and +Z asks for walls on −X and −Y
- **THEN** it gets both walls

#### Scenario: Face with an arm
- **WHEN** a connector with arms +X, +Y and +Z asks for walls on −X and +X
- **THEN** it only gets the wall on −X, because the stock leaves the +X arm there

#### Scenario: Face with a panel slot
- **WHEN** an extension along X with a panel slot on +Y asks for walls on −Y and +Y
- **THEN** it only gets the wall on −Y

### Requirement: Only on connectors that stand on their bottom
A connector SHALL only get a shoe if it has arms, no arm towards −Z and no panel slot on its −Z
face, because the connector below sits right under its bottom, where an arm or a panel would go.
The reducing sleeve has no arms and gets no shoe.

#### Scenario: Arm towards −Z
- **WHEN** a connector with arms +X, +Y and −Z asks for walls on −X and −Y
- **THEN** it gets no shoe

#### Scenario: Reducing sleeve
- **WHEN** a connector without arms asks for a wall on −Y
- **THEN** it gets no shoe

### Requirement: Shoe wall size
Each shoe wall SHALL be as thick as the socket wall and lie half the clearance outside its face,
because it holds a connector of the same outer size below with the same play as a socket holds its
stock. It SHALL reach down from the connector's bottom, half the stock size by default or a custom
depth, like the corner shoe of the eave connector, because that holds the connector below while
the box above still lifts straight off.

#### Scenario: Custom depth
- **WHEN** a connector with arms −X, +X and +Z has a wall on −Y and a shoe depth of 6
- **THEN** its wall reaches from z = −13.5 down to −19.5

### Requirement: Shoe wall length and collar
Each wall SHALL run along the connector's whole bottom on its face, out to the outside of a
neighbouring wall, so two walls close the corner. A collar twice as high as the walls are thick
SHALL join the walls to the connector above its bottom, from its faces out to the walls, so the
joint isn't a weak spot.

#### Scenario: Box corner with the default socket
- **WHEN** a connector with arms +X, +Y and +Z has walls on −X and −Y
- **THEN** its walls lie at x = −16 … −13.6 and y = −16 … −13.6, from z = −13.5 down to −24.5, each
  running from −16 to 38.5 along the other axis, with a collar from the hub's faces out to the
  walls from z = −13.5 up to −8.7

#### Scenario: Box edge with one wall
- **WHEN** a connector with arms −X, +X and +Z has a wall on −Y
- **THEN** the wall lies at y = −16 … −13.6 from x = −38.5 to 38.5, and z = −13.5 down to −24.5

### Requirement: Stacking on the connector below
A connector with a shoe SHALL stand on the flat top of a connector of the same socket below it,
touching it only in that top face, with its faces in the planes of the faces below, because then
stacked boxes line up flush and the upper box lifts off. The shoe adds no height, so stacked boxes
are as high as both boxes together and the stock is cut as without a shoe.

#### Scenario: Two box corners stacked
- **WHEN** a connector with arms +X, +Y and +Z and walls on −X and −Y stands on a connector with arms
  +X, +Y and −Z whose center is 27 below its own
- **THEN** the two don't overlap, the walls lie 0.1 outside the lower connector's −X and −Y faces,
  and the upper connector's −X and −Y faces lie in the planes of the lower one's

#### Scenario: Height of two stacked boxes
- **WHEN** a box 500 high over its connectors stands on another box 500 high, on shoes
- **THEN** the stack is 1000 high and each box's vertical stocks are cut to 446

### Requirement: Connector with a shoe is one printable piece
A connector with a shoe SHALL be a single connected solid that doesn't overlap its inserted stock,
because it is printed in one piece and must take its stock.

#### Scenario: Corner and edge with shoes
- **WHEN** the box corner with walls on −X and −Y and the box edge with a wall on −Y are built, with
  and without gussets
- **THEN** each is one piece and its inserted stock doesn't overlap it
