## ADDED Requirements

### Requirement: Screws per arm in the customizer
While screws are on, the model SHALL offer one switch "Screws in … arm" per arm of a box connector,
named after the arm, on by default so the default model doesn't change. An arm switched off SHALL
get no screw holes, because its stock may be glued in instead, while the other arms keep theirs.

#### Scenario: Glued arm in a corner
- **WHEN** the arms are +X, +Y and +Z with M3 screws and "Screws in +Z arm" is off
- **THEN** the +X and +Y arms each have their screw hole on top and the +Z arm has none

#### Scenario: No screws
- **WHEN** screws are set to none
- **THEN** no "Screws in … arm" switch is offered
