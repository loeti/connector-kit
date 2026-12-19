import Cadova

/// Connector for stock: hub, sockets, gussets, panel slots and shoe, built from a ``ConnectorConfiguration``.
/// The hub is centered at the origin.
public struct Connector: Geometry3D {
    public let configuration: ConnectorConfiguration

    public init(_ configuration: ConnectorConfiguration) {
        self.configuration = configuration
    }

    public var body: any Geometry3D {
        @Environment(\.tolerance) var tolerance
        let layout = ConnectorLayout(configuration: configuration, clearance: tolerance)

        Union {
            if let hub = layout.hub {
                hub
            }
            for socket in layout.sockets {
                socket.outline
            }
            for gusset in layout.gussets {
                gusset
            }
            for slot in layout.panelSlots {
                slot
            }
            if let shoe = layout.shoe {
                shoe
            }
        }
        .subtracting {
            // Cavities, openings and screw holes come after the union, so nothing protrudes into them
            for socket in layout.sockets {
                socket.negativeBody
            }
            for opening in layout.hubOpenings {
                opening
            }
            if let hubSocket = layout.passThroughHubSocket {
                hubSocket.negativeBody
            }
        }
    }
}

/// The stock inserted into a connector, for use as background reference geometry.
public struct InsertedStock: Geometry3D {
    public let configuration: ConnectorConfiguration
    public let length: Double

    public init(_ configuration: ConnectorConfiguration, length: Double) {
        self.configuration = configuration
        self.length = length
    }

    public var body: any Geometry3D {
        @Environment(\.tolerance) var tolerance
        let layout = ConnectorLayout(configuration: configuration, clearance: tolerance)

        for piece in layout.stockPieces(length: length) {
            piece
        }
    }
}

/// The panels in a connector's panel slots, for use as background reference geometry.
public struct InsertedPanel: Geometry3D {
    public let configuration: ConnectorConfiguration
    public let length: Double
    public let height: Double

    /// - Parameters:
    ///   - length: How far each panel continues beyond the hub on each side that has an arm.
    ///   - height: How far each panel stands out of its face.
    public init(_ configuration: ConnectorConfiguration, length: Double, height: Double) {
        self.configuration = configuration
        self.length = length
        self.height = height
    }

    public var body: any Geometry3D {
        @Environment(\.tolerance) var tolerance
        let layout = ConnectorLayout(configuration: configuration, clearance: tolerance)

        for piece in layout.panelPieces(length: length, height: height) {
            piece
        }
    }
}

extension Connector {
    /// Extension along X with panel slots on +Y and +Z, with the stock and the panels shown as
    /// reference.
    @GeometryBuilder3D
    package static var preview: any Geometry3D {
        let configuration = ConnectorConfiguration(
            socket: PreviewDefaults.socket,
            socketDepth: PreviewDefaults.socketDepth,
            arms: [Arm(.minX), Arm(.maxX)],
            screw: PreviewDefaults.screw,
            panelSlots: PanelSlots(faces: [.maxY, .maxZ])
        )

        Connector(configuration)
            .adding {
                InsertedStock(configuration, length: 2 * PreviewDefaults.socketDepth)
                    .inBackground()
                InsertedPanel(configuration, length: 2 * PreviewDefaults.socketDepth, height: 2 * PreviewDefaults.socketDepth)
                    .inBackground()
            }
            .withTolerance(PreviewDefaults.clearance)
    }
}

extension Connector {
    /// Bottom corner of a box (+X, +Y, +Z) with shoe walls on −X and −Y, standing on the top corner
    /// of a box below (+X, +Y, −Z), with the stock of both as reference.
    @GeometryBuilder3D
    package static var stackingPreview: any Geometry3D {
        let upper = stackingConfiguration([.maxX, .maxY, .maxZ], shoe: ShoeOptions(walls: [.minX, .minY]))
        let lower = stackingConfiguration([.maxX, .maxY, .minZ], shoe: nil)
        let hub = PreviewDefaults.socketDimensions.outerWidth

        Connector(upper)
            .adding {
                InsertedStock(upper, length: 2 * PreviewDefaults.socketDepth)
                    .inBackground()
                Connector(lower)
                    .adding {
                        InsertedStock(lower, length: 2 * PreviewDefaults.socketDepth)
                    }
                    .translated(z: -hub)
                    .inBackground()
            }
            .withTolerance(PreviewDefaults.clearance)
    }

    private static func stackingConfiguration(_ arms: [DirectionalAxis<D3>], shoe: ShoeOptions?) -> ConnectorConfiguration {
        ConnectorConfiguration(
            socket: PreviewDefaults.socket,
            socketDepth: PreviewDefaults.socketDepth,
            arms: arms.map { Arm($0) },
            screw: PreviewDefaults.screw,
            gussets: .quarterDisc(overhang: 8),
            shoe: shoe
        )
    }

    /// Connector along a box's bottom edge (−X, +X, +Z) with a shoe wall on its outer side (−Y).
    @GeometryBuilder3D
    package static var edgeShoePreview: any Geometry3D {
        let configuration = ConnectorConfiguration(
            socket: PreviewDefaults.socket,
            socketDepth: PreviewDefaults.socketDepth,
            arms: [Arm(.minX), Arm(.maxX), Arm(.maxZ)],
            screw: PreviewDefaults.screw,
            gussets: .quarterDisc(overhang: 8),
            shoe: ShoeOptions(walls: [.minY])
        )
        Connector(configuration)
            .withTolerance(PreviewDefaults.clearance)
    }
}

