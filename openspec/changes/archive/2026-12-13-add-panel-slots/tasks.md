# Tasks

Written as a guide for implementing by hand. Each step names where the code goes and how to check
it. Write each test first and watch it fail before implementing the rule.

## 1. Configuration

- [x] 1.1 Add `PanelSlots` (faces, optional panel thickness, optional depth) in `Sources/ConnectorKit/Connector/` and a `panelSlots` property on `ConnectorConfiguration`, empty by default. Verify: the whole test suite still passes unchanged.

## 2. Component

- [x] 2.1 Create `Components/PanelSlot.swift`: two wall boxes built from the face, flush edge, range along the axis, face distance, slot width, wall thickness and depth (see design.md for the wall positions). Verify with a test that measures one `PanelSlot` on its own: for a +Z slot flush with +X, 51 long, face distance 13.5, slot width 13.7, wall 2.4, depth 11, the bounds are x = −5 … 13.5, z = 13.5 … 24.5 and the volume is 2 × 2.4 × 11 × 51 = 2692.8.
- [x] 2.2 Add `package static var preview` to `PanelSlot` and a model "Panel slot" to `Sources/Previews/main.swift`. Verify: run the Previews scheme with `--model "Panel slot"` and look at it in Cadova Viewer.

## 3. Layout rule

- [x] 3.1 Add `panelSlots: [PanelSlot]` to `ConnectorLayout`: only for straight connectors with at least one arm, only faces parallel to the axis, resolved thickness and depth, flush edge in the positive direction across the face, range from the hub face plus the socket depth on each side with an arm. Verify with layout tests (no geometry needed): the extension −Y/+Y with a +Z slot gives one slot flush with +X from y = −25.5 to 25.5; the adapter +X gives one slot flush with +Y from x = −0.5 to 25.5; a −Y slot on an extension along X is flush with +Z; a corner, the reducing sleeve and a slot on +X of an extension along X give none.
- [x] 3.2 Test the sizing rules in the layout: defaults 13.5 and 11 for 22 mm stock in a 27 socket; panel thickness 30 is capped to 22; with 25 mm stock in a 27 socket the slot walls are 1.2.

## 4. Geometry

- [x] 4.1 Add the slots to the `Union` in `Connector.swift`. Verify with geometry tests (copy the pattern from `ConnectorGeometryTests.swift`, screws off): the extension −Y/+Y with a +Z slot measures 27 × 51 × 38 and is 2692.8 larger in volume than without; the corner with a +Z slot has the same volume as without.
- [x] 4.2 Test four maximum slots (arms −X/+X, panel thickness 22, slots on all four side faces): one component and 10771.2 more volume than without slots.
- [x] 4.4 Add `panelPieces(length:height:)` to the layout and an `InsertedPanel` next to `InsertedStock`. Verify with tests: the extension's panel spans x = −2.5 … 11, y = −50.5 … 50.5, z = 13.5 … 63.5 and doesn't overlap the connector; the adapter's panel spans x = −0.5 … 50.5.
- [x] 4.3 Check visually: render the extension with slots on +Y and +Z and a section across the axis; each slot's outer wall is flush with the positive edge and the slot is open from end to end.

## 5. Customizer

- [x] 5.1 Add the parameters in `ParametricConnector.swift`: face switches only for straight connectors with arms, panel thickness and slot depth (choice + custom value) only while a slot is on. Verify: the default model `Models/Connector.3mf` is unchanged (52³, 40 349 mm³), and with arms −X/+X and "Panel slot on +Z" on, the model has the 13.7 × 11 slot.
- [x] 5.3 Add "Show panel" next to "Show stock", offered only while a slot is on. Verify: with it on, the 3MF marks the panel as not printable.
- [x] 5.2 Check that the parameter switches appear and disappear as specified, locally in a customizer build or after pushing on https://loeti.github.io/connector-kit/.

## 6. Documentation

- [x] 6.1 README: add the panel slot parameters to the parameter table and a line about panel slots in "Connectors". Verify: every spec link in the README still resolves.

## 7. Fixes after testing

- [x] 7.1 Outside edge: away from a single neighbouring slot, otherwise the positive edge. Verify with layout tests for +Y/+Z, −Y/−Z, +Z/−Z and +Y/+Z/−Y (see the spec scenarios).
- [x] 7.2 Screws on a slotted face are centered in the slot: add an offset across the face to `ScrewPlacement`, set it in the layout, apply it in `Socket`. Verify: the extension −Y/+Y with a +Z slot has its +Z screw holes at x = 4.25, its −Z holes at x = 0, and the same volume as with centered holes.

## 8. Panels between arms

- [x] 8.1 Add `ArmPair` and `betweenArms` to `PanelSlots`. Verify: the whole test suite still passes unchanged.
- [x] 8.2 Share the outer-side rule between gussets and corner panels; a pair with a panel keeps its gusset. Verify: gusset tests unchanged; corner +X/+Y with a panel has one gusset, the tee with one panel has two.
- [x] 8.3 Turn valid pairs into two slots each in the layout. Verify with layout tests for the spec scenarios: corner +X/+Y (faces, lengths, flush −Z), tee with two panels, +X/+Y/−Z (flush +Z), ±Z arms (none).
- [x] 8.4 Geometry: corner +X/+Y with a panel measures 52 × 52 × 27 and is one piece; without gussets its volume is the bare corner plus 2059.2; with gussets the gusset and both slots lie entirely within it.
- [x] 8.5 Inserted panel for corners: x, y = 13.5 … 63.5, z = −11 … 2.5, no overlap with the connector.
- [x] 8.6 Customizer: "Panel between … and …" switches for the valid pairs; the shared panel parameters; the cut-length line in the description. Verify in a local customizer build; the default model is unchanged.
- [x] 8.7 Check visually: corner and tee with panels, and a section through a corner slot.
- [x] 8.8 README: panels between arms and their cut lengths.

## 9. Gusset replaces the outer slot wall

- [x] 9.1 `PanelSlot.drawsOuterWall`, default true; the layout sets it to false for slots of a pair with a gusset. Verify: corner with a panel and gussets is the gusseted corner plus 1029.6; without gussets the bare corner plus 2059.2; the tee with one panel keeps both gussets.

## 10. Panels with arms on both sides, screws off the outer sides

- [x] 10.1 Every pair of perpendicular arms can hold a panel; without an outer side it sits on the − side. Verify: +X/+Y with ±Z flush −Z with outer walls; six arms with two panels flush −Z and −X, no gussets.
- [x] 10.2 Screws skip the arm's outer sides (gussets and corner panels). Verify: +X/+Y/−Z screws on +Y and +X, on top without gussets; default corner with two screws per arm has both +X screws on +Z; an extension keeps +Z/−Z.

## Workflow follow-up

- Archive the change with `/opsx:archive` so `panel-slots` moves to `openspec/specs/`.
