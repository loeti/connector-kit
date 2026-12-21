# Connector Kit

Parametric, 3D-printable connectors for square stock, such as wooden battens, built with
[Cadova](https://github.com/tomasf/Cadova). Every dimension follows from a few reusable sizing
rules, so the same code makes a corner for 22 mm battens or a tee for 30 mm tubes.

![A three-way corner, an extension, a tee joining a stock to a perpendicular stock, and a tee joining three stocks](Images/connectors.png)

**[Open the customizer](https://loeti.github.io/connector-kit/)** to set the parameters, preview
the connector in 3D and download a 3MF file for your slicer. It runs entirely in your browser.

## Connectors

A connector has a socket (arm) along any of the six axis directions. Turning arms on and off,
and choosing whether the stock passes through, gives the
[target constructions](openspec/specs/target-constructions/spec.md):

| Construction | Arms | Other parameters | Size |
|---|---|---|---|
| Reducing sleeve (adapter) | none | pass-through X, stock 13, outer size 22 | 22 × 22 × 22 |
| Extension of two stocks | −Y, +Y | 2 screws per arm | 27 × 51 × 27 |
| Tee joining three stocks | −X, +X, +Y | | 77 × 52 × 27 |
| Tee joining a stock to a perpendicular stock | −X, +X, −Y | pass-through X, no gussets | 77 × 52 × 27 |
| Corner with two stocks | +X, +Y | | 52 × 52 × 27 |
| Corner with three stocks | +X, +Y, +Z | | 52 × 52 × 52 |
| Box corner for stacking | +X, +Y, +Z | Shoe wall on −X and −Y | 54.5 × 54.5 × 63 |
| Gable eave fixed on a box corner | eave connector, eave beam +Y | Eave support "Box corner", gable side −Y, both box stocks | 53.6 × 52 × 96.4 |

Sizes are for 22 mm stock with the default parameters.

### Panel slots

Connectors can also hold panels, such as plywood sheets: a
[panel slot](openspec/specs/panel-slots/spec.md) is a pair of walls on a socket face that the
panel slides into. With the default parameters a slot takes a 13.5 mm panel, 11 mm deep.

![An extension holding two panels at a box edge, a corner holding a frame infill, a tee holding two panels, and a three-way corner holding the three sides of a box](Images/panels.png)

| Construction | Arms | Panels | Where the panels sit |
|---|---|---|---|
| Box edge | −X, +X | Panel slot on +Y and +Z | along the stock; two slots on neighbouring faces form a box corner with the stock inside |
| Frame with an infill | +X, +Y | Panel between +X and +Y | in the corner between the arms, flush with the bottom |
| Tee with two infills | −X, +X, +Y | Panel between −X and +Y, between +X and +Y | one panel in each corner |
| Box corner | +X, +Y, +Z | all three "Panel between …" | the three sides of a box, flush with the outside |

- **Along the stock:** straight connectors (an extension, or a single arm as an adapter with
  stop) take slots on any side face, running along the whole connector. A single slot, or two on
  opposite faces, is flush with the edge in the positive direction.
- **Between arms:** any two perpendicular arms of a corner or tee can hold a panel. Both arms get
  a slot on the outer side, where the gusset sits; the gusset takes the place of the outer slot
  walls. If the third axis has arms in both directions, the panel sits on the − side.
- **Screws:** a screw on a slotted face goes on the wider part of the face: in the slot, so it can
  be driven before the panel goes in, or beside the slot of a thin panel, whose slot is too narrow
  for the countersink (a 4 mm panel leaves 18 mm beside its 4.2 mm slot). Screws stay off the outer
  sides, where gussets and corner panels sit flush.
- **Cut lengths:** measured over the connectors, cut a panel between arms like the stock along
  its edges. A 1000 × 600 frame takes stocks of 946 and 546 and a 946 × 546 panel.
- **Thickness per panel:** each panel can have its own thickness, such as a thick floor with
  thinner walls. "Thickness of panel …" next to each switched-on slot or panel keeps "Same as
  panels" or takes its own value. The outer wall stays flush with the outside, so only the inner
  wall moves: an 18 mm floor in a box corner with 13.5 mm walls gets an 18.2 mm slot, its walls
  still flush with the bottom.

The reducing sleeve doesn't offer slots.

### Stacking boxes

A box connector can stand on the connector below it, so boxes built with the kit stack: a
[shoe](openspec/specs/connector-shoes/spec.md) is a set of short walls hanging down from the
connector's bottom, 0.1 mm outside the faces of the connector below. The box above can't slide off
but lifts straight off.

- **Walls:** "Shoe wall on …" switches one wall per side face. A box's bottom corner takes walls on
  its two outer sides, a tee or extension along a bottom edge one on its outer side. Each wall runs
  along the connector's whole bottom, and two walls close the corner.
- **Where:** only on side faces without an arm or a panel slot, and only on connectors without an
  arm or a panel slot towards −Z, where the connector below sits.
- **Size:** walls as thick as the socket wall, reaching down half the stock size (11 mm) unless
  "Shoe depth" says otherwise. A collar above the bottom joins them to the connector.
- **Height:** the shoe adds no height. Two boxes 500 mm high stack to 1000 mm, with the stock cut
  as without a shoe.
- **Print orientation:** the bottom isn't flat with a shoe. Print the connector on the outer side
  of a wall, such as −X for the box corner: the wall lies on the bed, and only the 2.5 mm step from
  the wall to the face above needs support.

### Gable roof

A box can carry a removable gable roof. Set "Connector type" to a ridge or an eave connector;
the [roof connectors](openspec/specs/roof-connectors/spec.md) take the rafters at the roof pitch,
15° to 60°, and the ridge and eave beams along the box's length.

![A box with walls and a gable roof with roof panels and gable walls, a ridge connector, an eave connector with a saddle, and an eave connector with a corner shoe](Images/roof.png)

| Connector | Joins | Rests on |
|---|---|---|
| Ridge connector | two rafters at the ridge, and the ridge beam (one arm at a gable, two in between) | the rafters |
| Eave connector with a saddle | a rafter and the eave beam | a channel over the box's top stock, between the corners |
| Eave connector with a corner shoe | a gable rafter and the eave beam | the flat top of a box's top corner, with walls around its two outer faces |
| Eave connector on a box corner | a gable rafter, the eave beam, the box's post and, optionally, its top stock along the gable end and along the eave | nothing: the box's top corner is part of it |

- **Removable:** saddle and corner shoe hold the roof without screws, so it lifts off. A screw
  through the outer saddle wall can fix it.
- **Gables flush with the box:** the corner shoe puts the gable rafters right above the box's top
  corners. Set "Gable side" to the box end the gable is at: each roof needs two corner-shoe
  connectors for −Y and two for +Y. The same eave connector, turned 180°, fits the other eave.
- **One height:** every eave connector's hub stands at the height of the corners' top, so gables
  on corner shoes and intermediate rafters on saddles line up.
- **Intermediate rafters** go anywhere along the box on saddles, for example around a vent in a
  greenhouse roof.
- **Roof panels:** with "Roof panels" on, each rafter gets a slot on the faces towards a beam
  arm, flush with the roof's outer side, so a panel fills the field between two rafter pairs,
  like a box wall. The slots and the panel stop short of the beam socket, so an open strip stays
  along the ridge.
- **Gable walls:** "Gable panel" puts a slot under each rafter on the gable side; a pentagon panel
  closes the gable, 2.5 mm inside the box end. The eave connectors get a foot under the panel's
  lower corners, so the gable wall lifts off with the roof. On a corner shoe the gable side is the
  shoe's.
  Panel thickness and slot depth are shared with the box panel slots; "Roof panel thickness" and
  "Gable panel thickness" can give each its own, such as a gable wall thinner than the roof skin.
- **Fixed roof on a box corner:** with "Eave support" set to "Box corner", the eave connector and
  the box's top corner are one part, the eave hub right on top of the corner's hub, where a +Z arm
  would be. The roof stays on the box, and all heights and cut lengths stay as with a corner shoe.
  The post (−Z) is always there; "Box stock along the gable end" (−X, under the rafter) and "Box
  stock along the eave" (under the eave beam) can each be switched off. The box part has the box
  connector's gussets, panels between arms and screws.
- **Side wall up to the eave beam:** on a box corner without the stock along the eave, "Side wall
  between … and −Z" puts slots under the eave beam and on the post, flush with the outside, so the
  box's side wall reaches up to the eave beam. Cut it one hub taller than a wall under the box's
  top stock: 473 mm for a box 500 mm high.
- **Inside and outside:** the gable side sets the box corner's outside: +X, the gable side and the
  top. Gussets and corner panels sit flush with these sides and screws stay off them, whichever
  box stock is switched off.
- **Gable wall down to the floor:** on a box corner without the stock along the gable end, the
  gable wall continues down as the box end wall, one panel. The post gets a slot on its −X face
  in line with the gable slot, so the panel's vertical edge runs along the post; its base sits in
  the lower corners' "Panel between …" slots. The eave part doesn't hold it downwards. "Box height"
  gives its size: for a box 600 × 500 at 30°, 545.8 mm wide and 636.2 mm high with 478.6 mm
  vertical edges.
- **Print orientation:** print the ridge connector upside down, on its flat top, and an eave
  connector on its outer side (+X), where hub, beam sockets and saddle wall form one face. On a box
  corner the box's hub, the post and the stock along the eave lie in the same face.

For a box 600 mm wide over its outside at 30°, cut the rafters to 303.8 mm; the roof rises
192.4 mm above the box's corners. The roof panels are 295.1 mm long along the rafters and, across
them, as long as the beams between their rafter pairs; the gable wall is a pentagon 545.8 mm wide
and 160.7 mm high with 3.1 mm vertical edges. With "Show cut lengths" on, the customizer shows these
values for the current pitch and box width.

## Cut lengths

Plan a frame by its outer size, measured over the connectors. Each stock is then cut shorter by
how far the stock ends from the connector's outer face: the hub size, 27 mm by default.

For a box of 1000 × 600 × 500 mm with three-way corners, every stock loses 2 × 27 = 54 mm:

| Edges | Count | Cut length |
|---|---|---|
| 1000 | 4 | 946 mm |
| 600 | 4 | 546 mm |
| 500 | 4 | 446 mm |

Where a dimension is measured to the center of a connector, such as a tee within a side, subtract
half the hub (13.5 mm) at that end instead. An extension adds no length: its 1 mm stop lip is
within the cutting tolerance, so two stocks of 1000 mm make 2000 mm. With "Show cut lengths" on,
the customizer shows these values for the current parameters, and the rules are specified in
[cut-lengths](openspec/specs/cut-lengths/spec.md).

## Parameters

| Parameter | Default | Description |
|---|---|---|
| Stock size | 22 mm | Width of the square stock |
| Clearance | 0.2 mm | Total play between stock and socket (both sides combined); also added to the screw holes |
| Socket depth | 25 mm | How far the stock goes into each socket |
| Wall sizing | Outer size | Size the sockets by their outer size or by their wall thickness |
| Outer size / Wall thickness | 27 mm / 2.4 mm | The value for the chosen wall sizing |
| Minimum wall thickness | 1.2 mm | The wall is never thinner than this |
| Arm towards ±X/±Y/±Z | +X, +Y, +Z | Which arms the connector has |
| Pass-through | None | Axis along which the stock runs straight through; only applies with arms in both directions along it, or without any arms (reducing sleeve) |
| Gussets | On | Quarter-disc plates between perpendicular arms |
| Gusset overhang | 8 mm | How far the gusset's arc bulges into the corner between the arms; gussets end at the socket ends |
| Screws | M3 | Countersunk screw (M2–M6) or none |
| Screws per arm | 1 | One or two screws per socket |
| Screws in … arm | On | One switch per arm while there are screws; off leaves out the arm's screw holes, for stock that is glued in |
| Panel slot on … | Off | One switch per side face; only offered on straight connectors with arms |
| Panel between … and … | Off | One switch per pair of perpendicular arms on corners and tees; the gusset forms the slot's outer side |
| Panel thickness | Half the socket size | Panel thickness for the slots of box and roof connectors, or a custom value; capped at the stock size |
| Thickness of panel … | Same as panels | One per switched-on slot or panel between arms: the shared panel thickness, or a custom value for this panel only; capped at the stock size |
| Slot depth | Half the stock size | How far the panel goes into the slot, or a custom value |
| Shoe wall on … | Off | One switch per side face that can take a wall: no arm or panel slot on it, and none towards −Z |
| Shoe depth | Half the stock size | While a shoe wall is on: how far the walls reach down over the connector below, or a custom value |
| Connector type | Box connector | Box, ridge or eave connector; the parameters below "Outer size" apply to box connectors, the roof parameters to ridge and eave connectors |
| Roof pitch | 30° | Angle of the rafters, 15° to 60° |
| Ridge/Eave beam towards ±Y | Both on | Beam arms of a roof connector; switch one off at a gable |
| Eave support | Saddle | Saddle, corner shoe, box corner or none |
| Saddle depth / Saddle screw | Half the stock size / Off | How far the saddle reaches down over the box's stock, and an optional screw through its outer wall |
| Gable side / Shoe depth | −Y / Half the stock size | The box end of the gable for a corner shoe or box corner, and how far the corner shoe's walls reach down |
| Box stock along the gable end / along the eave | On / On | Arms of a box corner for the box's top stock: towards −X under the rafter, and along the eave under the eave beam; with either, the box corner also offers gussets and "Panel between …" like a box connector |
| Roof panels | Off | Slots for the roof panels on the rafter faces towards a beam arm |
| Gable panel | None | Slot for the gable wall under the rafters on −Y or +Y; a switch on a corner shoe, which sets the side |
| Roof panel thickness / Gable panel thickness | Same as panels | While roof panels or a gable panel are on: the shared panel thickness, or a custom value for these panels only |
| Box width | 600 mm | While the cut lengths are shown: outer width of the box, for the rafter and panel cut lengths in the description |
| Box height | 500 mm | While the cut lengths are shown: height of the box over its connectors, for the size of a gable wall that continues as the box end wall |
| Show stock | Off | Shows the inserted stock as reference; it isn't printed |
| Show panel | Off | Shows the panel in each slot as reference; it isn't printed |
| Show cut lengths | Off | Adds the cut lengths of the stock and the panels to the description; off, it stays short so the parameters stay in view |

## Sizing rules

Every dimension follows from a few rules, for example: the wall is
`(outer size − stock − clearance) / 2` but never thinner than the minimum, so 22 mm stock in a
27 mm socket gets a 2.4 mm wall (2.4 + 0.1 + 22 + 0.1 + 2.4 = 27).

The rules are specified with [OpenSpec](https://github.com/Fission-AI/OpenSpec) in
[`openspec/specs`](openspec/specs), each with its reason and concrete scenarios:

| Spec | Covers |
|---|---|
| [socket-sizing](openspec/specs/socket-sizing/spec.md) | Stock, clearance, wall thickness and its minimum |
| [screws](openspec/specs/screws/spec.md) | Hole sizes, countersinks, which faces get screws, screws in the hub |
| [connector-layout](openspec/specs/connector-layout/spec.md) | Arms, hub, stop lip, pass-through |
| [gussets](openspec/specs/gussets/spec.md) | Quarter-disc gussets between the arms and where they sit |
| [customizer](openspec/specs/customizer/spec.md) | The parametric model, its parameters and publishing |
| [target-constructions](openspec/specs/target-constructions/spec.md) | The constructions the kit must produce |
| [cut-lengths](openspec/specs/cut-lengths/spec.md) | Where the stock ends and how to work out cut lengths |
| [panel-slots](openspec/specs/panel-slots/spec.md) | Slots for a panel along the stock, between arms, between rafters and under gable rafters: where they apply, sizes and placement |
| [roof-connectors](openspec/specs/roof-connectors/spec.md) | Ridge and eave connectors, pitch, saddle and corner shoe |
| [connector-shoes](openspec/specs/connector-shoes/spec.md) | Shoe walls under box connectors for stacking boxes: where they go, size and placement |
| [eave-box-corners](openspec/specs/eave-box-corners/spec.md) | An eave connector and a box's top corner in one part, for a roof that stays on: optional box stock, inside and outside, side wall and gable wall continued down |

Changes to the rules start as an OpenSpec change proposal in `openspec/changes`.

## Using the library

Add the package to your own Cadova project:

```swift
.package(url: "https://github.com/loeti/connector-kit.git", from: "1.0.0")
```

Versions follow [Semantic Versioning](https://semver.org): within a major version, the public API
of `ConnectorKit` stays source compatible, and a model built with the same configuration keeps its
geometry unless a rule in `openspec/specs/` is fixed.

and build a connector from a configuration:

```swift
import Cadova
import ConnectorKit

let corner = ConnectorConfiguration(
    socket: SocketSpec(stock: Stock(size: 22), wallRule: WallRule(.outerSize(27))),
    socketDepth: 25,
    arms: [Arm(.maxX), Arm(.maxY), Arm(.maxZ)],
    screw: .countersunk(.m3),
    gussets: .quarterDisc(overhang: 8)
)

await Model("Corner") {
    Connector(corner)
        .withTolerance(0.2)
}
```

Roof connectors work the same way, with `RoofConnectorConfiguration` and `RoofConnector`:

```swift
let gableEave = RoofConnectorConfiguration(
    kind: .eave,
    socket: SocketSpec(stock: Stock(size: 22), wallRule: WallRule(.outerSize(27))),
    socketDepth: 25,
    pitch: 30°,
    beamArms: [.maxY],
    support: .cornerShoe(CornerShoeOptions(gableSide: .minY))
)

await Model("Gable eave") {
    RoofConnector(gableEave)
        .withTolerance(0.2)
}
```

The building blocks (`Hub`, `Socket`, `ScrewHole`, `Gusset`, `PanelSlot`, `Saddle`,
`CornerShoe`) are public as well, for parts that aren't connectors.

## Building

Requires Swift 6.3 and macOS 15 or later.

```sh
swift run Connectors    # writes Models/Connector.3mf with the default parameters
swift test              # checks the sizing rules, dimensions, volumes and fit
```

Open the 3MF file in [Cadova Viewer](https://github.com/tomasf/CadovaViewer), which reloads it
whenever it's rebuilt, or in any slicer.

Each component also has a preview, declared next to its code like `#Preview` in SwiftUI. The
`Previews` target writes them to `Models/Previews/`; build a single one with its group path:

```sh
swift run Previews --model "Previews/Panel slot"
```

The `Checks` workflow runs on every pull request and on `main`: it builds every target and runs
the tests on Linux with Swift 6.4.0, builds the customizer without publishing it, and validates the
OpenSpec specs and changes strictly (archived changes with all tasks done). Locally, the same
OpenSpec check is `openspec validate --all --strict`.

The customizer is published on GitHub Pages by the `Customizer` workflow on every push to
`main`. To build it locally, install the Swift 6.4.0 toolchain from swift.org
(`swiftly install 6.4.0`) and run:

```sh
swift package generate-customizer --product Connectors
python3 -m http.server --directory Customizer 8000
```

## License

[MIT](LICENSE)
