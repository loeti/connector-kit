# Using the library

Add the package to your own Cadova project:

```swift
.package(url: "https://github.com/loeti/connector-kit.git", from: "1.0.0")
```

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

## Versions

Versions follow [Semantic Versioning](https://semver.org): within a major version, the public API
of `ConnectorKit` stays source compatible, and a model built with the same configuration keeps its
geometry unless a rule in `openspec/specs/` is fixed.

[← Connector Kit](../README.md)
