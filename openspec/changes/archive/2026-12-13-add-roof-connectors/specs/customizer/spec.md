## MODIFIED Requirements

### Requirement: One parametric model
The executable SHALL define a single model, "Connector", whose shape follows entirely from its
parameters. There SHALL be no list of predefined variants; every shape is a combination of
parameter values. A connector type parameter SHALL choose between the box connector, the ridge
connector and the eave connector, because they share stock, socket and screw parameters, and one
model keeps the customizer a single page.

#### Scenario: Local build
- **WHEN** the executable runs without a customizer
- **THEN** it writes Models/Connector.3mf with the default parameters: a three-way box corner with
  arms +X, +Y and +Z, 22 mm stock, outer size 27, socket depth 25, M3 screws and automatic gussets

## ADDED Requirements

### Requirement: Roof connector parameters
For roof connector types, the model SHALL offer the pitch (default 30°, 15° to 60°) and beam arm
switches along −Y and +Y (both on); for the eave connector the eave support (saddle by default,
corner shoe or none) with saddle depth and saddle screw (off), or gable side (−Y) and shoe depth,
depths defaulting to half the stock size. The box connector's arm switches, pass-through, gussets
and panel parameters SHALL NOT be offered, because they don't apply to roof connectors.

#### Scenario: Eave connector type
- **WHEN** the connector type is set to eave
- **THEN** the customizer offers pitch, "Eave beam towards −Y", "Eave beam towards +Y", eave
  support, saddle depth and saddle screw, and no arm switches for the six axis directions

#### Scenario: Corner shoe
- **WHEN** the eave support is set to corner shoe
- **THEN** the customizer offers gable side and shoe depth instead of saddle depth and saddle screw

### Requirement: Roof cut-length report
For roof connector types, the model description SHALL report the rafter stop distance, and for a
box width parameter (default 600, used only for this report) the rafter cut length, the ridge
height and the beam deduction, so the user can cut the roof without measuring the model.

#### Scenario: Default ridge connector
- **WHEN** the customizer shows the ridge connector with the default parameters
- **THEN** the description states a rafter stop distance of 13.5, rafters of 303.8 for a box 600
  wide, a ridge center 165.4 above the eave centers, and 27 off each beam end at a gable
