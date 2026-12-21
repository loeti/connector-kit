# Development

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

## Images

The first image of the README is the `Gallery` preview, rendered with Blender in a Docker container
(or the Blender in `$BLENDER`):

```sh
swift run Previews --model "Previews/Gallery"
Scripts/render-gallery/render.sh    # writes Images/kit.png
```

The colours are the parts' colours in `Sources/Previews/Gallery.swift`.

## Sizing rules and specs

Every dimension follows from a few rules, for example: the wall is
`(outer size − stock − clearance) / 2` but never thinner than the minimum, so 22 mm stock in a
27 mm socket gets a 2.4 mm wall (2.4 + 0.1 + 22 + 0.1 + 2.4 = 27).

The rules are specified with [OpenSpec](https://github.com/Fission-AI/OpenSpec) in
[`openspec/specs`](../openspec/specs), each with its reason and concrete scenarios:

| Spec | Covers |
|---|---|
| [socket-sizing](../openspec/specs/socket-sizing/spec.md) | Stock, clearance, wall thickness and its minimum |
| [screws](../openspec/specs/screws/spec.md) | Hole sizes, countersinks, which faces get screws, screws in the hub |
| [connector-layout](../openspec/specs/connector-layout/spec.md) | Arms, hub, stop lip, pass-through |
| [gussets](../openspec/specs/gussets/spec.md) | Quarter-disc gussets between the arms and where they sit |
| [customizer](../openspec/specs/customizer/spec.md) | The parametric model, its parameters and publishing |
| [target-constructions](../openspec/specs/target-constructions/spec.md) | The constructions the kit must produce |
| [cut-lengths](../openspec/specs/cut-lengths/spec.md) | Where the stock ends and how to work out cut lengths |
| [panel-slots](../openspec/specs/panel-slots/spec.md) | Slots for a panel along the stock, between arms, between rafters and under gable rafters: where they apply, sizes and placement |
| [roof-connectors](../openspec/specs/roof-connectors/spec.md) | Ridge and eave connectors, pitch, saddle and corner shoe |
| [connector-shoes](../openspec/specs/connector-shoes/spec.md) | Shoe walls under box connectors for stacking boxes: where they go, size and placement |
| [eave-box-corners](../openspec/specs/eave-box-corners/spec.md) | An eave connector and a box's top corner in one part, for a roof that stays on: optional box stock, inside and outside, side wall and gable wall continued down |

Changes to the rules start as an OpenSpec change proposal in `openspec/changes`.

[← Connector Kit](../README.md)
