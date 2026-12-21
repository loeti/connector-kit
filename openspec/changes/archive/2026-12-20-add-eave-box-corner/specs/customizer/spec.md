## MODIFIED Requirements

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

## ADDED Requirements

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
While a box corner without the stock along the gable end holds a gable panel, the model SHALL offer
"Box height" (default 500, over the connectors, used only for the report) and the description
SHALL report the panel as the gable wall and box end wall in one, because its size then depends on
the box height.

#### Scenario: Default box with a continued gable wall
- **WHEN** an eave connector at 30° on a box corner without the stock along the gable end holds a
  gable panel, for a box 600 wide and 500 high
- **THEN** the description states one panel 545.8 wide, 636.2 high, with 478.6 vertical edges
