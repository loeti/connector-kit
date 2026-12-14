# Tasks

## 1. Box panels

- [x] 1.1 `PanelSlots.faceThicknesses` and `betweenArmsThicknesses` (empty by default, new init parameters with defaults); `ConnectorLayout.panelSizing(for face:)` and `panelSizing(for pair:)` resolve `override ?? shared` through `PanelSizing`; existing `PanelSlotTests` stay green
- [x] 1.2 `sideFaceSlots` and `cornerPanelSlots` use the sizing of their own panel; tests that fail without the change: box corner with an 18 floor (walls z = 7.1 … 9.5, wall panel still y = 2.6 … 5), box edge with a 10 panel on +Y (walls z = −0.9 … 1.5, +Z unchanged), shared 10 with an 18 override, override 30 equals 22, override without a panel and override equal to the shared thickness leave the volume unchanged
- [x] 1.3 Screw centered in an overridden slot; test: extension along Y with a 10 panel on +Z puts the screw at x = 6.0
- [x] 1.4 `sideFacePanelPieces` and `cornerPanelPieces` use the panel's own thickness; test: 18 corner panel spans z = −11 … 7 and doesn't overlap the connector
- [x] 1.5 Geometry check: render a box corner (+X, +Y, +Z) with an 18 floor and 10 walls, with and without gussets, and a box edge with mixed slots, with "Show panel" on; inspect visually (cadova-viewer) that walls stay on their faces and panels sit flush with the outside

## 2. Roof panels

- [x] 2.1 `RoofPanels.roofPanelThickness` and `gablePanelThickness` (`nil` by default); `RoofLayout.roofPanelSizing` and `gablePanelSizing`; existing `RoofPanelTests` stay green
- [x] 2.2 Roof rules use `roofPanelSizing` (`roofSlotRange`, `roofPanelRange`, `roofPanelSlots`, roof pieces) and gable rules use `gablePanelSizing` (`gableSlot`, `gableFoot`, `rafterScrewOffset`, gable piece); tests: 8 gable on a 30° ridge gives 8.2 gable slots, 13.7 roof slots and screw offset 7.0; eave foot y = −13.5 … −0.5; roof override 10 equals shared 10 in slot start, panel end and panel length for a box 600, panel range 1.0 … 11.0
- [x] 2.3 Geometry check: render ridge and eave connectors at 30° and 60° with a 8 gable and 10 roof panel, "Show panel" on; inspect visually and keep the existing one-piece / no-overlap tests passing for those values (add them as test arguments)
- [x] 2.4 Roof report states the roof panel thickness in the roof panel line and the gable panel thickness in the gable line; test with default roof and 8 gable panel

## 3. Customizer

- [x] 3.1 `PanelThicknessOverride` choice and a helper declaring "Thickness of panel …" / "Custom thickness of panel …" right after each switched-on side-face and between-arms switch; wired into `PanelSlots`; verify in the built model that only switched-on panels offer the choice and the default model is unchanged
- [x] 3.2 "Roof panel thickness" while roof panels are on and "Gable panel thickness" while a gable panel is on; wired into `RoofPanels`; verify in the built model and the browser, including the report text

## 4. Documentation and previews

- [x] 4.1 README: per-panel thickness in the panel slot section (thick floor, thin walls example) and the new rows in the parameter table; "Box with roof" preview uses a thicker floor than its walls; render the preview and update `Images/panels.png` / `Images/roof.png` if they change
