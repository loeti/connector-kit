## ADDED Requirements

### Requirement: Shoe switches for box connectors
For box connectors with at least one arm, no arm towards −Z and no panel slot on −Z, the model
SHALL offer one switch "Shoe wall on …" per side face ±X and ±Y that has no arm and no panel slot,
all off by default so the default model doesn't change, because only those faces can take a wall.
The description SHALL say that the shoe stands on the connector below, so the box above lifts off.

#### Scenario: Default corner
- **WHEN** the arms are +X, +Y and +Z
- **THEN** the switches "Shoe wall on −X" and "Shoe wall on −Y" are offered, both off, and no shoe
  depth

#### Scenario: Arm towards −Z
- **WHEN** the arms are +X, +Y and −Z
- **THEN** no shoe parameter is offered

#### Scenario: Extension with a panel slot
- **WHEN** only the arms −X and +X are on and "Panel slot on +Y" is on
- **THEN** only the switch "Shoe wall on −Y" is offered

### Requirement: Shoe depth in the customizer
While at least one shoe wall is on, the model SHALL offer "Shoe depth", half the stock size by
default or a custom value, because the depth only matters with a wall.

#### Scenario: Box corner for stacking
- **WHEN** the arms are +X, +Y and +Z and both shoe walls are on
- **THEN** "Shoe depth" is offered, set to half the stock size, and the model has walls on −X and
  −Y 11 deep
