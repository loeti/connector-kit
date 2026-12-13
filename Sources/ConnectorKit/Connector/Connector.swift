import Cadova

/// Connector for stock: hub, sockets, gussets and panel slots, built from a ``ConnectorConfiguration``.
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
