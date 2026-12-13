# Tasks

## 1. Configuration and rules

- [x] 1.1 Add `RoofConnectorConfiguration` (type ridge/eave, socket spec, pitch, beam arms −Y/+Y, saddle on/off, saddle depth, saddle screw, screw, screws per arm) with a precondition for 15°…60°; test that 70° is rejected
- [x] 1.2 Add `RoofLayout` with rafter directions and stop distances; tests: rafter direction at 30°, ridge stop 13.5 at 30° and 23.4 at 60°, eave stop 13.5

## 2. Components

- [x] 2.1 Rafter socket: `Socket` along ±X rotated about Y, outline from the center, cavity from the stop; test opening 22.2 and wall 2.4 measured perpendicular to the rafter
- [x] 2.2 Add `Saddle` with preview; test bounds x ±13.5, z −24.5…−13.5 and the volume of two walls 2 × 2.4 × 11 × 77 = 4065.6
- [x] 2.3 Saddle screw hole through the +X wall at y = 0, z = −21.5; test the hole center and that it removes material
- [x] 2.4 Eave support (none, saddle, corner shoe); saddle spacer of 2.5 so all eave hubs stand at the corners' top; tests: saddle bounds z −27…−13.5 and volume (2 × 2.4 × 13.5 + 22.2 × 2.5) × 77, spacer 2.5
- [x] 2.5 Add `CornerShoe` with preview; tests: walls at 13.6…16, z −24.5…−13.5, volume walls 2.4 × (54.5 + 27.1) × 11 plus collar (2.5 × 54.5 + 27 × 2.5) × 4.8, eave connector on a shoe in one piece, and standing on a top corner without overlap, touching only its top face

## 3. Roof connectors

- [x] 3.1 Add `RoofConnector` (union outlines, subtract negatives); tests: ridge at 30° with both arms 80.2 × 77 × 44.4, eave at 30° with both arms and saddle 53.6 × 77 × 57.9
- [x] 3.2 Screws towards the inside of the roof (rafter underside, ridge beam −Z, eave beam −X); layout tests per arm
- [x] 3.3 Inserted stock for reference (rafters, beams, and the box stock under the saddle); tests: one piece and no overlap for ridge at 30°, 45° and 60° and eave at 15° and 60°
- [x] 3.4 Previews "Ridge connector", "Eave connector", "Corner shoe" and "Eave connector on a corner"; render them
- [x] 3.5 Preview "Box with roof": box 600 × 800 × 400 with walls, gables on corner shoes flush with the box ends, an intermediate pair on saddles; render it

## 4. Cut lengths

- [x] 4.1 Rafter cut length, ridge height and beam deduction; tests: box 600 at 30° gives 303.8, 165.4 and 192.4; at 60° gives 536.1; roof 1000 long gives beams of 946

## 5. Customizer

- [x] 5.1 Connector type parameter; box parameters only for the box type; the default model stays identical (52³, 40 348.6 mm³)
- [x] 5.2 Roof parameters (pitch, beam arms, eave support with saddle depth and screw or gable side and shoe depth, box width for the report) behind their conditions; check the parameter list in the built model.wasm for ridge and eave
- [x] 5.3 Roof cut-length report in the description; update the model description in `main.swift`
- [x] 5.4 Build the customizer locally and check ridge and eave in the browser

## 6. Documentation

- [x] 6.1 README: roof section with the two connectors, saddle and corner shoe, pitch, cut-length example and print orientation; image of a roof on a box
