# Tasks

## 1. Rules

- [x] 1.1 Roof panels (on/off) and gable side (none, −Y, +Y) in `RoofConnectorConfiguration`; an eave connector on a corner shoe uses the shoe's gable side
- [x] 1.2 Extract the shared panel sizing (thickness default and cap, slot depth) used by `ConnectorLayout` and `RoofLayout`; existing panel slot tests stay green
- [x] 1.3 `RoofLayout.roofSlotStart` and `roofPanelEnd` from the beam socket outline in the rafter plane; tests: 30° eave 18.4 / 18.5, ridge 18.4 / 17.1; 60° eave slot 18.4, ridge 23.4
- [x] 1.4 `RoofLayout.roofPanelSlots`: one `PanelSlot` per rafter face towards a beam arm (face ±Y, flush edge +Z in the socket frame, length start…stop + depth); tests for gable and intermediate ridge and eave connectors
- [x] 1.5 `RoofLayout.gableSlots`: one `PanelSlot` per rafter socket (face −Z, flush edge on the gable side, length stop…stop + depth); layout tests for ridge and eave at 30°

## 2. Geometry

- [x] 2.1 Rotate all panel slots with their rafter sockets and add them to `RoofConnector`; test the added volume of a gable eave connector at 30°: 2 walls × 2.4 × 11 × 25 = 1320; and of a roof panel slot: 2 walls × 2.4 × 11 × 20.1
- [x] 2.2 Test that no slot wall reaches into a beam cavity or its own rafter's cavity (a roof slot into none), for ridge and eave at 15°, 30°, 45° and 60°, and that each connector stays one piece
- [x] 2.3 Rafter screws centered in the gable slot (offset 4.25 towards the gable side); test
- [x] 2.4 Reference panel pieces along the roof and gable slots; test no overlap with the connector or the beam and rafter stock
- [x] 2.5 Clearance test: the full gable pentagon for a box 600 at 30° and 60° doesn't overlap ridge, eave connectors, corner shoes or box stock, apex 2.2 below the ridge hub
- [x] 2.6 Previews "Ridge connector with panels" and "Eave connector with panels"; "Box with roof" gets roof panels and gable walls; render

- [x] 2.7 Gable foot on eave connectors with a gable panel and gable slots cut at the hub's underside; tests: foot bounds, eave at 45° adds walls + foot 1320 + 1110, walls stop at z = −13.5 at 30°, gable eave on a corner doesn't overlap it at 15°/30°/60°; the gable panel stands 2.5 above the corners' top

## 3. Cut lengths and customizer

- [x] 3.1 Roof panel and gable panel sizes in the roof report; tests: box 600 at 30° gives roof panel 295.1 and gable 545.8 / 3.1 / 160.7, at 45° gable 545.8 / 5.4 / 278.3
- [x] 3.2 "Roof panels" and "Gable panel" parameters and the shared panel parameters for roof types; check in the built model.wasm and in the browser

## 4. Documentation

- [x] 4.1 README: roof skin and gable walls, the four eave variants, panel size example; image
