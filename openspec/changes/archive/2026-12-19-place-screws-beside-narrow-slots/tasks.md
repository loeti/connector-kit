# Tasks

## 1. Screw position on slotted faces

- [x] 1.1 One shared rule for the screw position across a slotted face (slot center or center of the free part, slot on a tie), used by `screwPlacements(for:)` on box connectors; tests that fail without the change: extension −Y/+Y with a 4 panel on +Z puts the screws at x = −4.5, default panel stays 4.25, −Z stays 0; the connector with the 4 panel is one piece and its screw holes don't cut the slot walls (volume equals connector without slot walls cut)
- [x] 1.2 `RoofLayout.rafterScrewOffset` uses the same rule; tests: default gable panel on −Y stays −4.25, 4 gable panel gives +4.5; existing roof tests stay green
- [x] 1.3 Geometry check: render the extension with a 4 panel on +Z (section through the screw) and look that the countersink sits on the free part, clear of the slot wall

## 2. Documentation

- [x] 2.1 README "Screws" bullet in the panel slot section: the screw goes on the wider part, in the slot or beside a thin panel's slot; parameter table row "Screws in … arm"

## 3. Screws per arm

- [x] 3.1 "Screws in … arm" switch per arm after "Screws per arm", only while screws are on, on by default; an arm switched off becomes `Arm(_, screws: [])`; test in the library that an arm with `screws: []` has no screw hole (corner +X/+Y/+Z: volume larger by one hole than with screws on +Z); verify in the built customizer that the switches appear only with screws and the default model is unchanged
