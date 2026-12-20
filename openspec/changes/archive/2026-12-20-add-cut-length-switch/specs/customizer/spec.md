## ADDED Requirements

### Requirement: Cut lengths on request
The model SHALL offer "Show cut lengths", off by default, and the description SHALL contain the
cut-length report only while it is on, ending otherwise with a hint to the switch, because the
customizer shows the description above the parameters and a long report pushes them out of view.
A note about an ignored pass-through SHALL appear either way.

#### Scenario: Default model
- **WHEN** the customizer shows the default three-way corner
- **THEN** "Show cut lengths" is offered and off, and the description has no cut lengths but says
  to switch on "Show cut lengths"

#### Scenario: Ignored pass-through without cut lengths
- **WHEN** the pass-through is X on the default three-way corner and the cut lengths are off
- **THEN** the description still states that the pass-through along X is ignored, once

## MODIFIED Requirements

### Requirement: Customizer reports cut-length deductions
While the cut lengths are shown, the model description SHALL report, for the current parameters,
the stop distance and the outer offset of the arms, the deduction per stock for a frame measured
over the connectors, and which axis the stock passes through, if any, so the user can work out cut
lengths without measuring the model.

#### Scenario: Default corner
- **WHEN** the customizer shows the default three-way corner with "Show cut lengths" on
- **THEN** the description states that the stock ends 13.5 from the connector's center and 27 from
  its outer face, so a stock between two such corners is cut 54 shorter than the frame dimension

#### Scenario: Extension
- **WHEN** only the arms −Y and +Y are on and "Show cut lengths" is on
- **THEN** the description states that the stocks are cut to the total length, as the stop lip is
  within the cutting tolerance

#### Scenario: Pass-through
- **WHEN** the stock passes through along X and "Show cut lengths" is on
- **THEN** the description states that the stock along X runs through without a stop

### Requirement: Roof cut-length report
For roof connector types, while the cut lengths are shown, the model SHALL offer a box width
parameter (default 600, used only for this report) and the description SHALL report the rafter
stop distance, the rafter cut length, the ridge height and the beam deduction for it, so the user
can cut the roof without measuring the model.

#### Scenario: Default ridge connector
- **WHEN** the customizer shows the ridge connector with the default parameters and "Show cut
  lengths" on
- **THEN** the description states a rafter stop distance of 13.5, rafters of 303.8 for a box 600
  wide, a ridge center 165.4 above the eave centers, and 27 off each beam end at a gable

#### Scenario: Cut lengths off
- **WHEN** the customizer shows the ridge connector with "Show cut lengths" off
- **THEN** "Box width" isn't offered and the description has no cut lengths

### Requirement: Box height for the continued gable wall
While the cut lengths are shown and a box corner without the stock along the gable end holds a
gable panel, the model SHALL offer "Box height" (default 500, over the connectors, used only for the
report) and the description SHALL report the panel as the gable wall and box end wall in one,
because its size then depends on the box height.

#### Scenario: Default box with a continued gable wall
- **WHEN** an eave connector at 30° on a box corner without the stock along the gable end holds a
  gable panel, for a box 600 wide and 500 high, with "Show cut lengths" on
- **THEN** the description states one panel 545.8 wide, 636.2 high, with 478.6 vertical edges

#### Scenario: Cut lengths off
- **WHEN** the same eave connector is shown with "Show cut lengths" off
- **THEN** "Box height" isn't offered
