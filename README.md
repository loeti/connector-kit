# Connector Kit

A Swift library for parametric, 3D-printable connectors for square stock, such as 22 × 22 mm
wooden battens, built on [Cadova](https://github.com/tomasf/Cadova). Describe a connector with a
configuration, and the library derives every dimension from a few sizing rules: sockets, walls,
screw holes, gussets, slots for panels and the roof connectors of a gable roof. Your Cadova model
turns it into a 3MF file for the slicer.

![The whole kit, each connector in its own colour. Back row: a box corner with a shoe for stacking, a ridge connector, and eave connectors on a saddle, on a corner shoe and on a box corner. Front row: a three-way corner, an extension, a tee, a cross with a post, a box corner and a box edge with slots for walls](Images/kit.png)

Without writing code, the **[customizer](https://loeti.github.io/connector-kit/)** builds the same
connectors in the browser and downloads them as 3MF files.

## What's in the kit

Three connector types join the battens:

| Type | Joins | Configuration |
|---|---|---|
| **Box connector** | Battens along up to six directions: extensions, corners, tees, crosses and reducing sleeves | `ConnectorConfiguration` → `Connector` |
| **Ridge connector** | Two rafters at the ridge of a gable roof, and the ridge beam | `RoofConnectorConfiguration` → `RoofConnector` |
| **Eave connector** | A rafter and the eave beam, resting on the box below or printed in one with its top corner | `RoofConnectorConfiguration` → `RoofConnector` |

On top of that, the connectors hold **walls**: slots take a panel along a batten, between two
arms of a corner, between the rafters and under the gable rafters. **Shoes** under a box's bottom
connectors let it stand on another box. With these you build frames and racks, boxes with walls,
stacking boxes, and boxes with a removable or fixed gable roof, such as a greenhouse.

## Using the library

Add the package and the `ConnectorKit` product to your Cadova project. Like Cadova, it needs C++
interoperability on every target that uses it:

```swift
// swift-tools-version: 6.3
import PackageDescription

let package = Package(
    name: "MyBox",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(url: "https://github.com/tomasf/Cadova.git", from: "1.3.0"),
        .package(url: "https://github.com/loeti/connector-kit.git", from: "1.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "MyBox",
            dependencies: [
                "Cadova",
                .product(name: "ConnectorKit", package: "connector-kit"),
            ],
            swiftSettings: [.interoperabilityMode(.Cxx)]
        ),
    ]
)
```

Build a connector from a configuration:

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

- **Panels and shoes:** `PanelSlots` on a configuration adds slots along the stock or between
  arms, `ShoeOptions` adds a shoe, `RoofPanels` adds roof and gable slots.
- **Reference geometry:** `InsertedStock`, `InsertedPanel`, `InsertedRoofStock` and
  `InsertedRoofPanels` show the stock and panels in place, for checking an assembly.
- **Cut lengths:** `ConnectorLayout` and `RoofLayout` give stop distances and cut deductions;
  `CutLengthReport` and `RoofCutLengthReport` put them in words.
- **Building blocks:** `Hub`, `Socket`, `ScrewHole`, `Gusset`, `PanelSlot`, `Saddle`,
  `CornerShoe` and `Shoe` are public as well, for parts that aren't connectors.

Versions follow [Semantic Versioning](https://semver.org): within a major version, the public API
of `ConnectorKit` stays source compatible, and a model built with the same configuration keeps its
geometry unless a rule in `openspec/specs/` is fixed.

## Building and development

Requires Swift 6.3 and macOS 15 or later, or Linux with Fontconfig (`libfontconfig1-dev`).

| Target | What it is |
|---|---|
| `ConnectorKit` | The library |
| `Connectors` | The parametric model behind the customizer |
| `Previews` | A preview of each component and assembly, like `#Preview` in SwiftUI |
| `ConnectorKitTests` | Sizing rules, dimensions, volumes, fit and cut lengths |

```sh
swift build
swift test                                          # checks the rules, dimensions, volumes and fit
swift run Connectors                                # writes Models/Connector.3mf with the default parameters
swift run Previews                                  # writes every preview to Models/Previews/
swift run Previews --model "Previews/Panel slot"    # just one, by its group path
```

Open the 3MF files in [Cadova Viewer](https://github.com/tomasf/CadovaViewer), which reloads them
whenever they're rebuilt, or in any slicer.

### Rules and specs

Every dimension follows from a few rules, for example: the wall is
`(outer size − stock − clearance) / 2` but never thinner than the minimum, so 22 mm stock in a
27 mm socket gets a 2.4 mm wall (2.4 + 0.1 + 22 + 0.1 + 2.4 = 27).

The rules are specified with [OpenSpec](https://github.com/Fission-AI/OpenSpec) in
[`openspec/specs`](openspec/specs), each with its reason and concrete scenarios, and the tests
check them:

| Spec | Covers |
|---|---|
| [socket-sizing](openspec/specs/socket-sizing/spec.md) | Stock, clearance, wall thickness and its minimum |
| [screws](openspec/specs/screws/spec.md) | Hole sizes, countersinks, which faces get screws, screws in the hub |
| [connector-layout](openspec/specs/connector-layout/spec.md) | Arms, hub, stop lip, pass-through |
| [gussets](openspec/specs/gussets/spec.md) | Quarter-disc gussets between the arms and where they sit |
| [panel-slots](openspec/specs/panel-slots/spec.md) | Slots for a panel along the stock, between arms, between rafters and under gable rafters |
| [connector-shoes](openspec/specs/connector-shoes/spec.md) | Shoe walls under box connectors for stacking boxes |
| [roof-connectors](openspec/specs/roof-connectors/spec.md) | Ridge and eave connectors, pitch, saddle and corner shoe |
| [eave-box-corners](openspec/specs/eave-box-corners/spec.md) | An eave connector and a box's top corner in one part, for a roof that stays on |
| [cut-lengths](openspec/specs/cut-lengths/spec.md) | Where the stock ends and how to work out cut lengths |
| [target-constructions](openspec/specs/target-constructions/spec.md) | The constructions the kit must produce |
| [customizer](openspec/specs/customizer/spec.md) | The parametric model, its parameters and publishing |

Changes to the rules start as an OpenSpec change proposal in `openspec/changes`, with a test for
every new or changed rule. `openspec validate --all --strict` checks specs and changes.

### Checks and publishing

- **Pull requests:** the `Checks` workflow runs on every pull request and on `main`. It builds
  every target and runs the tests on Linux with Swift 6.4.0, builds the customizer without
  publishing it, and validates the OpenSpec specs and changes (archived changes with all tasks
  done).
- **Customizer:** the `Customizer` workflow publishes it on GitHub Pages on every push to `main`.
  To build it locally, install the Swift 6.4.0 toolchain from swift.org (`swiftly install 6.4.0`)
  and run:

  ```sh
  swift package generate-customizer --product Connectors
  python3 -m http.server --directory Customizer 8000
  ```

- **Images:** the image at the top is the `Gallery` preview, rendered with Blender in a Docker
  container, or the Blender in `$BLENDER`. The colours are the parts' colours in
  `Sources/Previews/Gallery.swift`.

  ```sh
  swift run Previews --model "Previews/Gallery"
  Scripts/render-gallery/render.sh    # writes Images/kit.png
  ```

## Guides

What the connectors do, with sizes for 22 mm battens:

- [Box connectors, panels and stacking](docs/box-connectors.md)
- [Gable roof](docs/gable-roof.md): ridge and eave connectors, roof panels and gable walls
- [Cut lengths](docs/cut-lengths.md): how long to cut the battens for a frame of a given size
- [Customizer parameters](docs/parameters.md)

## License

[MIT](LICENSE)
