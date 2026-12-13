## ADDED Requirements

### Requirement: Roof and gable panels in the customizer
For roof connector types, the model SHALL offer "Roof panels" (off by default) and "Gable panel"
with the choices none (default), −Y side and +Y side, using the corner shoe's gable side instead of
asking again; with either panel it SHALL offer the shared panel thickness, slot depth and show
panel parameters, and the description SHALL report the panel sizes for the box width, because the
panels are cut together with the rafters.

#### Scenario: Ridge connector with roof and gable panels
- **WHEN** the connector type is ridge, roof panels are on and the gable panel is on the −Y side
  with default values
- **THEN** the customizer offers panel thickness, slot depth and show panel, and the description
  states roof panels 295.1 long and a gable panel of 545.8 × 160.7 with 3.1 vertical edges for a
  box 600 wide

#### Scenario: Eave connector on a corner shoe
- **WHEN** the connector type is eave with a corner shoe on the −Y side
- **THEN** "Gable panel" is a switch, and an enabled gable panel lies on the −Y side

### Requirement: Roof panels as reference only
With show panel on, a piece of each roof and gable panel along its slots SHALL be shown as a
background part that isn't printed, like the panels of box connectors.

#### Scenario: Download with panels
- **WHEN** show panel is on for a ridge connector with roof and gable panels and the model is
  downloaded
- **THEN** the 3MF file marks the panel pieces as not printable
