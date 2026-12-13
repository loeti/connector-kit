# gussets Specification

## Purpose
Braces pairs of perpendicular arms with quarter-disc plates, placed so they add stiffness without
blocking the stock or the screws.

## Requirements

### Requirement: Quarter-disc gusset per pair of perpendicular arms
Each pair of perpendicular arms SHALL be braced by a quarter disc centered on the hub corner
opposite both arms, as thick as the socket wall, and clipped flush with the ends of both sockets,
so it never reaches beyond a socket and leaves no tabs. Its radius is the hub size plus the socket
depth plus the gusset overhang (default 8); the overhang only sets how far the arc bulges into the
corner between the arms.

#### Scenario: Reference corner
- **WHEN** 27 mm sockets with a depth of 25 and an overhang of 8 are used
- **THEN** the gusset radius is 27 + 25 + 8 = 60, each gusset ends at the socket ends 52 from its
  corner, and the three-way corner is 52 × 52 × 52

#### Scenario: Arc between the arms
- **WHEN** the same gusset is measured along its socket ends
- **THEN** it reaches √(60² − 52²) ≈ 29.9 from its corner there, 2.9 beyond the side of the socket

### Requirement: Automatic placement along the third axis
Each gusset SHALL sit flush with a hub face along the axis perpendicular to its two arms: on the −
side if that axis only has an arm in + direction (and vice versa), which gives a corner connector
flat back faces, and on the − side if that axis has no arm, which gives a flat bottom for printing.
If that axis has arms in both directions, the pair SHALL get no gusset, because a gusset in the
middle would split the space between the arms.

#### Scenario: Flat back faces
- **WHEN** a connector has arms +X, +Y and +Z
- **THEN** each of its three gussets is flush with the hub face on the − side of its third axis

#### Scenario: Arms in both directions
- **WHEN** a connector has arms −X, +X, −Y, +Y and +Z
- **THEN** only the four pairs in the XY plane get gussets, flush with the bottom, and the pairs
  with +Z get none

#### Scenario: Arms in all six directions
- **WHEN** a connector has arms in all six directions
- **THEN** it has no gussets

### Requirement: Gussets end at the sockets
Gussets SHALL end at the socket ends, so the stock is free wherever it leaves a socket and no
stock channel needs to be cut through a gusset.

#### Scenario: Stock longer than the sockets
- **WHEN** stock longer than the sockets is inserted into any connector with gussets
- **THEN** the stock doesn't overlap any gusset

### Requirement: The gusset replaces the outer slot wall
A pair of perpendicular arms that holds a panel SHALL keep its gusset, and the slots of that panel
SHALL get no outer wall, because the gusset lies on the same outer side in the same plane and
carries the panel there. This shows one clean arc instead of an arc with straight wall pieces; near
the socket ends, beyond the gusset's arc, the panel's outer face is open.

#### Scenario: Corner with a panel
- **WHEN** a connector has arms +X and +Y, 22 mm stock, an outer size of 27, 0.2 clearance,
  gussets with overhang 8, no screws and a panel between +X and +Y
- **THEN** it has one gusset at z = −13.5 … −11.1, both slots have only their inner wall, and the
  connector is 2 × (2.4 × 11 × 25) − 2.4 × 11 × 11 = 1029.6 larger in volume than the same corner
  without a panel

#### Scenario: Corner with a panel and no gussets
- **WHEN** the same connector has gussets off
- **THEN** both slots have their outer and inner walls, and the connector is 2059.2 larger in
  volume than the bare corner

#### Scenario: Tee with one panel
- **WHEN** a connector has arms −X, +X and +Y, gussets on and a panel between +X and +Y only
- **THEN** both pairs −X/+Y and +X/+Y have a gusset, and the slots of the pair +X/+Y have no outer
  wall
