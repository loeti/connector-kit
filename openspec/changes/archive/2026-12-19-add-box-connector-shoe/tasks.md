# Tasks

## 1. Shoe component

- [x] 1.1 General `Shoe` component (footprint X/Y ranges, wall faces ±X/±Y, gap, wall thickness, depth, top) with walls extended to a neighbouring wall's outside and a collar 2 × wall high; `CornerShoe` keeps its API and is built from `Shoe`; existing corner shoe and roof tests stay green, and the eave connector's volume and bounds on a corner shoe are unchanged (compare before/after in a test)

## 2. Box connector shoe

- [x] 2.1 `ShoeOptions` (walls, optional depth) and `ConnectorConfiguration.shoe` (`nil` by default); `ConnectorLayout.shoeWalls` resolves the walls that apply (arms, no −Z arm or −Z panel slot, faces without arm or side-face slot); tests that fail without the change: corner +X/+Y/+Z gets −X and −Y, a +X request is ignored, a +Y wall on an extension with a +Y slot is ignored, −Z arm and reducing sleeve get none
- [x] 2.2 `ConnectorLayout.shoe` from footprint, bottom and depth (half the stock size by default), added to `Connector.body`; tests: corner walls x/y = −16 … −13.6, z = −13.5 … −24.5, running −16 … 38.5, collar up to −8.7 (via bounds and ray-cast surfaces); edge tee −X/+X/+Z wall on −Y runs −38.5 … 38.5; depth 6 reaches −19.5; stacking corner is 54.5 × 54.5 × 63
- [x] 2.3 Stacking and printability tests: upper corner with shoe and lower corner +X/+Y/−Z 27 below don't interfere, walls 0.1 outside the lower faces; corner and edge with shoes are one piece with and without gussets, with panels between arms on, and their stock doesn't overlap
- [x] 2.4 Geometry check: render the stacking corner and the edge tee with shoe, isometric from both sides and a section through a wall, and inspect visually (cadova-viewer) that walls, corner and collar are closed and the connector stays one piece

## 3. Customizer

- [x] 3.1 "Shoe wall on …" switches after the panel parameters, only for faces that can take a wall and only on connectors that can have a shoe; "Shoe depth" (half the stock size / custom) while a wall is on; description of the shoe; verify in the built customizer (browser) the scenarios of the customizer spec: default corner offers −X/−Y, −Z arm offers none, extension with +Y slot offers only −Y, default model unchanged

## 4. Documentation and previews

- [x] 4.1 Preview "Stacked box corners": a corner with shoe on a lower top corner, with stock as reference; README: shoe section (stacking boxes, print orientation on a wall's outer side), parameter table rows, target construction table; render the preview and check it visually
