## MODIFIED Requirements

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
