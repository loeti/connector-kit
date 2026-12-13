# Spec Delta

## ADDED Requirements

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
