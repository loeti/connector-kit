# Tasks

## 1. Full hub for a box part

- [x] 1.1 Package-level `ConnectorConfiguration.keepsHub` (default `false`): `hubLength` returns the outer size on every axis, no stop lip opening, no side-face panel slots; test that a connector with only −Z and `keepsHub` has a 27 × 27 × 27 hub and its socket from z = −13.5 to −38.5 (fails without the flag: stop lip, socket from −0.5); all existing tests stay green

## 2. Box corner support in the roof layout

- [x] 2.1 `BoxCornerOptions` (gable side, gable-end stock, eave stock, gussets, panels between arms) and `EaveSupport.boxCorner`; `RoofLayout.boxCornerConfiguration` with arms −Z, optional −X, optional `gableSide.opposite`, `keepsHub`, the roof's socket and screws; `RoofConnector.body` adds the box part translated by −hub; `gableSide` uses the box corner's side; tests: hub of the box part at z = −40.5 … −13.5, arms per scenario (−Y with both stocks → −Z, −X, +Y; +Y without eave stock → −Z, −X), bounds 53.6 × 52 × 96.4 for the target construction, nothing beyond x = 13.5
- [x] 2.2 Screws of the box part with +Z as an outer side (explicit `Arm.screws` from `screwSides(for:)` minus `.maxZ`); tests: without the eave stock the −X arm's screw is on +Y (fails without the rule: on +Z), with both stocks −X → +Y, +Y → −X, post → +Y; mirrored for gable side +Y
- [x] 2.3 Gussets and panels between arms of the box part, through the box rules; tests: three gussets flush with −Y, +X and the top at z = −13.5 with both stocks; a panel between −X and −Z and the gable panel both at y = −11.0 … 2.5
- [x] 2.3a Outer sides of the box part fixed by the gable side (`fixedOuterSides` = +X, gable side, +Z): gussets, panels between arms and screws follow them with any combination of arms; tests: +Y gable without eave stock → gusset and −X/−Z panel on +Y, end wall at y = −2.5 … 11.0, −X screw on −Y; without gable-end stock → gusset and panel on +X; without gussets no screw on +X, the gable side or +Z (all fail with the arm rule alone)
- [x] 2.4 Gable foot with the gable-end stock as before; without it no foot and `postGableSlot` on the post's −X face, flush with the gable side, from z = −65.5 to −13.5, sized by the gable panel sizing; tests: slot walls y = −13.5 … 5.0, x = −13.5 … −24.5, opening y = −11.1 … 2.6 (ray-cast), no foot; no post slot without a gable panel
- [x] 2.4a Side wall up to the eave beam without the eave stock: the pair eave direction/−Z gives slots on the post's eave face and under the eave beam, flush with +X; post screw offset in the slot; reference piece; customizer "Side wall between … and −Z" with thickness; report line; tests: slot bounds x = −5.0 … 13.5, y = 13.5 … 38.5, z = −65.5 … −13.5, volume 2 × 2.4 × 11 × 66, opening clear, post screw on +Y with offset 4.25, regular panel with the eave stock, report text; preview "Eave connector with a side wall" checked in sections
- [x] 2.5 Reference geometry: `InsertedRoofStock` with the box part's stock, `InsertedRoofPanels` with the box part's panels and the gable piece continued down the post slot; one-piece and no-overlap tests for every combination of the two box stocks, with and without gussets and gable panel, gable side −Y and +Y
- [x] 2.6 Preview "Eave connector on a box corner" (gable −Y, both stocks, gable and roof panels, stock and panels as reference) and one without the gable-end stock; render both with cadova-viewer isometric from both sides, a section through the post slot and through the box/eave hub joint, and check visually that the part is closed, slots line up and stock fits

## 3. Cut lengths

- [x] 3.1 Size of the gable panel continued as the box end wall: base as the gable panel, height and vertical edges plus H − hub + gableBaseLift; tests: box 600 × 500 at 30° → 545.8 wide, 636.2 high, 478.6 vertical edges; box part stock deduction 27 (post of a 500 box cut to 446)

## 4. Customizer

- [x] 4.1 "Box corner" in "Eave support" with gable side, "Box stock along the gable end", "Box stock along the eave", gussets/overhang and the "Panel between …" switches with thickness of the box part; "Gable panel" as a switch using the box corner's side; "Box height" while a continued gable wall applies; report the combined panel; tests in `CutLengthReportTests` for the report text; verify in the built customizer (browser) the scenarios of the customizer spec: default box corner offers the three panel switches, post only offers none, the report states 545.8 × 636.2 with 478.6 edges

## 5. Documentation

- [x] 5.1 README: "Gable roof" section and table get the box corner (fixed roof, optional box stock, gable wall continued as end wall and not held towards −Z by this part, print on +X), parameter table rows, target construction row; render the preview image for the README if the roof image is updated
