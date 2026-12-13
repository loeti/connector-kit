# Spec Delta

## ADDED Requirements

### Requirement: Panel slot switches
The model SHALL offer panel slots only while the arms all lie on one axis and there is at least one
arm, because slots are ignored everywhere else. It SHALL then offer one switch per side face
parallel to that axis, named after the face, all off by default so the default model doesn't
change.

#### Scenario: Default corner
- **WHEN** the arms are +X, +Y and +Z
- **THEN** no panel slot parameter is offered

#### Scenario: Extension along X
- **WHEN** only the arms −X and +X are on
- **THEN** the switches "Panel slot on +Y", "Panel slot on −Y", "Panel slot on +Z" and
  "Panel slot on −Z" are offered, all off

### Requirement: Panel size parameters
While at least one panel slot is on, the model SHALL offer the panel thickness and the slot depth.
Each is either the rule's default (half the socket size, half the stock size) or a custom value;
the description of the custom panel thickness SHALL say that it is capped at the stock size.

#### Scenario: Slot switched on
- **WHEN** only the arms −X and +X are on and "Panel slot on +Z" is switched on
- **THEN** the panel thickness and the slot depth are offered, and with their defaults the model
  has a slot 13.7 wide and 11 deep on +Z

#### Scenario: No slot switched on
- **WHEN** only the arms −X and +X are on and no panel slot switch is on
- **THEN** neither the panel thickness nor the slot depth is offered

### Requirement: Panel as reference only
While at least one panel slot is on, the model SHALL offer "Show panel", off by default. With it
on, the panel in each slot SHALL be shown as a background part that isn't printed, like the
inserted stock.

#### Scenario: Show panel
- **WHEN** only the arms −X and +X are on, "Panel slot on +Z" is on and "Show panel" is on
- **THEN** the model shows a panel in the slot as a part that the 3MF file marks as not printable

### Requirement: Panels between arms in the customizer
For a connector that isn't straight, the model SHALL offer one switch per pair of perpendicular
arms, named after the pair, all off by default. While one is on, the panel
thickness, slot depth and "Show panel" SHALL be offered as for side-face slots, and the
description SHALL say that the panel is cut like the stock along its edges.

#### Scenario: Corner with two stocks
- **WHEN** the arms are +X and +Y
- **THEN** the switch "Panel between +X and +Y" is offered, off, and no side-face slot switch

#### Scenario: Default corner
- **WHEN** the arms are +X, +Y and +Z
- **THEN** the switches "Panel between +X and +Y", "Panel between +X and +Z" and "Panel between +Y
  and +Z" are offered, all off, and the default model is unchanged

#### Scenario: Arms in all six directions
- **WHEN** all six arms are on
- **THEN** twelve "Panel between …" switches are offered
