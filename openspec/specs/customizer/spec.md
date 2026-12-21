# customizer Specification

## Purpose
Exposes the connector as one parametric model, built locally with default values and published as
a web customizer, instead of a fixed catalogue of connector variants.

## Requirements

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

### Requirement: Parameters
The model SHALL offer these parameters with these defaults: stock size 22, clearance 0.2, socket
depth 25, wall sizing by outer size 27 (or by wall thickness 2.4), minimum wall thickness 1.2, one
switch per arm direction (+X, +Y, +Z on), pass-through none, gussets on with overhang 8, M3 screws,
one screw per arm, and show stock off. The clearance is applied as the tolerance of the whole model.

#### Scenario: Straight coupler from parameters
- **WHEN** only the arms −Y and +Y are on, gussets are off and there are two screws per arm
- **THEN** the model is a 51 long straight coupler with a stop lip and two screws per arm

### Requirement: Parameters appear only when they apply
A parameter that depends on another one SHALL only be offered while it has an effect: the outer
size or the wall thickness depending on the wall sizing, the gusset overhang only with gussets on,
and the number of screws only with screws.

#### Scenario: No screws
- **WHEN** screws are set to none
- **THEN** the number of screws per arm isn't offered

### Requirement: Inserted stock as reference only
With show stock on, the inserted stock SHALL be shown as a background part that isn't printed.

#### Scenario: Download
- **WHEN** show stock is on and the model is downloaded
- **THEN** the 3MF file marks the stock as not printable

### Requirement: Published customizer
Every push to main SHALL build the web customizer from the package and publish it on GitHub Pages.

#### Scenario: Push
- **WHEN** a change is pushed to main
- **THEN** https://loeti.github.io/connector-kit/ serves the customizer built from that commit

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

### Requirement: Ignored pass-through is explained
When the chosen pass-through is ignored, the model description SHALL say so and why, because the
pass-through choice can't be limited to the valid axes in the form.

#### Scenario: No arms along the axis
- **WHEN** only the arm +Z is on and the pass-through is X
- **THEN** the description states that the pass-through along X is ignored because it needs arms in
  both directions along X

#### Scenario: Valid pass-through
- **WHEN** the arms −X, +X and −Y are on and the pass-through is X
- **THEN** the description doesn't mention an ignored pass-through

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

### Requirement: Roof connector parameters
For roof connector types, the model SHALL offer the pitch (default 30°, 15° to 60°) and beam arm
switches along −Y and +Y (both on); for the eave connector the eave support (saddle by default,
corner shoe, box corner or none) with saddle depth and saddle screw (off), or gable side (−Y) and
shoe depth, depths defaulting to half the stock size. The box connector's arm switches,
pass-through, gussets and panel parameters SHALL NOT be offered, because they don't apply.

#### Scenario: Eave connector type
- **WHEN** the connector type is set to eave
- **THEN** the customizer offers pitch, "Eave beam towards −Y", "Eave beam towards +Y", eave
  support, saddle depth and saddle screw, and no arm switches for the six axis directions

#### Scenario: Corner shoe
- **WHEN** the eave support is set to corner shoe
- **THEN** the customizer offers gable side and shoe depth instead of saddle depth and saddle screw

#### Scenario: Box corner
- **WHEN** the eave support is set to box corner
- **THEN** the customizer offers gable side and the box corner's parameters instead of saddle depth
  and saddle screw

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

### Requirement: Roof and gable panels in the customizer
For roof connector types, the model SHALL offer "Roof panels" (off by default) and "Gable panel"
with the choices none (default), −Y side and +Y side, using the gable side of a corner shoe or box
corner instead of asking again; with either panel it SHALL offer the shared panel thickness, slot
depth and show panel parameters, and the description SHALL report the panel sizes for the box
width, because the panels are cut together with the rafters.

#### Scenario: Ridge connector with roof and gable panels
- **WHEN** the connector type is ridge, roof panels are on and the gable panel is on the −Y side
  with default values
- **THEN** the customizer offers panel thickness, slot depth and show panel, and the description
  states roof panels 295.1 long and a gable panel of 545.8 × 160.7 with 3.1 vertical edges for a
  box 600 wide

#### Scenario: Eave connector on a corner shoe
- **WHEN** the connector type is eave with a corner shoe on the −Y side
- **THEN** "Gable panel" is a switch, and an enabled gable panel lies on the −Y side

#### Scenario: Eave connector on a box corner
- **WHEN** the connector type is eave with a box corner on the +Y side
- **THEN** "Gable panel" is a switch, and an enabled gable panel lies on the +Y side

### Requirement: Roof panels as reference only
With show panel on, a piece of each roof and gable panel along its slots SHALL be shown as a
background part that isn't printed, like the panels of box connectors.

#### Scenario: Download with panels
- **WHEN** show panel is on for a ridge connector with roof and gable panels and the model is
  downloaded
- **THEN** the 3MF file marks the panel pieces as not printable

### Requirement: Thickness per box panel in the customizer
For each switched-on side-face slot and each switched-on panel between arms, the model SHALL offer
a thickness choice named after that panel, "Same as panels" by default or a custom value, because
panels of one connector can differ while most share one thickness. The custom value's description
SHALL say that it is capped at the stock size. The shared panel thickness stays.

#### Scenario: Box corner with a thicker floor
- **WHEN** the arms are +X, +Y and +Z, all three "Panel between …" switches are on, and "Thickness
  of panel between +X and +Y" is set to custom 18
- **THEN** the floor panel's slots are 18.2 wide and the other panels' slots 13.7 wide

#### Scenario: Only switched-on panels
- **WHEN** only the arms −X and +X are on and only "Panel slot on +Z" is on
- **THEN** "Thickness of panel on +Z" is offered, set to "Same as panels", and no thickness choice
  for +Y, −Y or −Z

#### Scenario: Default model unchanged
- **WHEN** a panel switch is turned on and its thickness choice keeps "Same as panels"
- **THEN** the model is the same as before this choice existed

### Requirement: Roof and gable panel thickness in the customizer
For roof connector types, the model SHALL offer "Roof panel thickness" while roof panels are on and
"Gable panel thickness" while a gable panel is on, each "Same as panels" by default or a custom
value, because the gable wall and the roof skin are often cut from different sheets.

#### Scenario: Thinner gable wall
- **WHEN** the connector type is ridge, roof panels are on, the gable panel is on the −Y side, and
  "Gable panel thickness" is set to custom 8
- **THEN** the gable slots are 8.2 wide and the roof panel slots 13.7 wide

#### Scenario: Roof panels off
- **WHEN** the connector type is eave, roof panels are off and the gable panel is on
- **THEN** "Gable panel thickness" is offered and "Roof panel thickness" is not

### Requirement: Panel thickness in the roof report
The roof cut-length report SHALL state the thickness each slot takes in the line of its panel: the
roof panel thickness with the roof panels and the gable panel thickness with the gable panel,
because the two can differ and each panel is cut from its own sheet.

#### Scenario: Different roof and gable panels
- **WHEN** a ridge connector has roof panels with the default thickness and a gable panel 8 thick
- **THEN** the description says the roof panel slots take panels 13.5 mm thick and the gable slots
  take a panel 8 mm thick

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

### Requirement: Box corner parameters
With the box corner support, the model SHALL offer "Box stock along the gable end" and "Box stock
along the eave" (both on), gussets with their overhang like a box connector, and one "Panel
between …" switch with its thickness choice per pair of the box part's arms, all off, because the
box part is built by the box connector's rules. It SHALL NOT offer shoe or pass-through parameters.

#### Scenario: Default box corner
- **WHEN** the eave support is box corner with gable side −Y and both box stocks on
- **THEN** the customizer offers "Panel between −X and +Y", "Panel between −X and −Z" and "Panel
  between +Y and −Z", gussets on with an overhang of 8

#### Scenario: Post only
- **WHEN** both box stocks are off with gable side −Y
- **THEN** no "Panel between …" switch and no gusset parameter is offered, but "Side wall between
  +Y and −Z", off

#### Scenario: Side wall in the report
- **WHEN** the stock along the eave is off and "Side wall between +Y and −Z" is on
- **THEN** a "Thickness of side wall" choice is offered and the description says to cut the side
  wall to the box height over the connectors less 27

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
