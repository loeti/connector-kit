## ADDED Requirements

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
