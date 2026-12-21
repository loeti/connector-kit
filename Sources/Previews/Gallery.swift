import Cadova
import ConnectorKit

/// The whole range of the kit side by side, each connector in its own colour, for the README's
/// first image: the roof connectors and a box corner with a shoe in the back row, the box
/// connectors, with and without panel slots, in the front row.
enum Gallery {
    /// Distance between the centres of neighbouring connectors in a row, and between the rows.
    static let pitch = 120.0
    static let rowPitch = 150.0

    @GeometryBuilder3D
    static var preview: any Geometry3D {
        // Name, colour, turn about Z so the sockets face the front, and the connector
        let rows: [[(String, Color, Angle, any Geometry3D)]] = [
            [
                ("Box corner with shoe", Color(hex: "#8E5CD9"), 45°, Self.box(
                    [.maxX, .maxY, .maxZ],
                    gussets: true,
                    shoe: ShoeOptions(walls: [.minX, .minY])
                )),
                ("Ridge connector", Color(hex: "#E53935"), -30°, Self.roof(.ridge, support: .none)),
                ("Eave connector on a saddle", Color(hex: "#00A0D6"), 135°, Self.roof(.eave, support: .saddle(SaddleOptions(hasScrew: true)))),
                ("Eave connector on a corner shoe", Color(hex: "#CFD8DC"), 135°, Self.roof(.eave, support: .cornerShoe(CornerShoeOptions(gableSide: .minY)))),
                ("Eave connector on a box corner", Color(hex: "#2E9E5B"), 135°, Self.roof(.eave, support: .boxCorner(BoxCornerOptions(
                    gableSide: .minY,
                    gussets: .quarterDisc(overhang: 8)
                )))),
            ],
            [
                ("Three-way corner", Color(hex: "#F28C28"), -135°, Self.box([.maxX, .maxY, .maxZ], gussets: true)),
                ("Extension", Color(hex: "#20B2AA"), -135°, Self.box([.minY, .maxY], screwsPerArm: 2)),
                ("Tee", Color(hex: "#F5C518"), -150°, Self.box([.minX, .maxX, .maxY], gussets: true)),
                ("Cross with post", Color(hex: "#E84A8A"), -135°, Self.box([.minX, .maxX, .minY, .maxY, .maxZ])),
                ("Box corner with walls", Color(hex: "#3A6FD8"), -135°, Self.box(
                    [.maxX, .maxY, .maxZ],
                    gussets: true,
                    panelSlots: PanelSlots(betweenArms: [
                        ArmPair(.maxX, .maxY), ArmPair(.maxX, .maxZ), ArmPair(.maxY, .maxZ),
                    ])
                )),
                ("Box edge with walls", Color(hex: "#7BC043"), -135°, Self.box([.minX, .maxX], panelSlots: PanelSlots(faces: [.maxY, .maxZ]))),
            ],
        ]

        for (rowIndex, row) in rows.enumerated() {
            let rowOffset = Double(row.count - 1) / 2
            for (index, (name, color, turn, connector)) in row.enumerated() {
                connector
                    .rotated(z: turn)
                    .aligned(at: .centerXY, .bottom)
                    .translated(x: (Double(index) - rowOffset) * pitch, y: Double(rowIndex) * -rowPitch)
                    .inPart(Part(name, color: color))
            }
        }
    }

    private static func box(
        _ arms: [DirectionalAxis<D3>],
        screwsPerArm: Int = 1,
        gussets: Bool = false,
        panelSlots: PanelSlots = PanelSlots(),
        shoe: ShoeOptions? = nil
    ) -> any Geometry3D {
        Connector(ConnectorConfiguration(
            socket: PreviewDefaults.socket,
            socketDepth: PreviewDefaults.socketDepth,
            arms: arms.map { Arm($0) },
            screw: PreviewDefaults.screw,
            screwsPerArm: screwsPerArm,
            gussets: gussets ? .quarterDisc(overhang: 8) : .none,
            panelSlots: panelSlots,
            shoe: shoe
        ))
        .withTolerance(PreviewDefaults.clearance)
    }

    private static func roof(_ kind: RoofConnectorKind, support: EaveSupport) -> any Geometry3D {
        RoofConnector(RoofConnectorConfiguration(
            kind: kind,
            socket: PreviewDefaults.socket,
            socketDepth: PreviewDefaults.socketDepth,
            pitch: 30°,
            beamArms: kind == .ridge ? [.minY, .maxY] : [.maxY],
            support: support,
            panels: RoofPanels(roofPanels: true, gableSide: kind == .ridge ? nil : .minY),
            screw: PreviewDefaults.screw
        ))
        .withTolerance(PreviewDefaults.clearance)
    }
}
