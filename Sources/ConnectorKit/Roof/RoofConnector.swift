import Cadova

/// Ridge or eave connector of a gable roof, built from a ``RoofConnectorConfiguration``.
/// The hub is centered at the origin.
public struct RoofConnector: Geometry3D {
    public let configuration: RoofConnectorConfiguration

    public init(_ configuration: RoofConnectorConfiguration) {
        self.configuration = configuration
    }

    public var body: any Geometry3D {
        @Environment(\.tolerance) var tolerance
        let layout = RoofLayout(configuration: configuration, clearance: tolerance)

        Union {
            layout.hub
            for socket in layout.beamSockets {
                socket.outline
            }
            for rafter in layout.rafters {
                layout.outline(of: rafter)
            }
            if let saddle = layout.saddle {
                saddle
            }
            if let shoe = layout.cornerShoe {
                shoe
            }
            if let foot = layout.gableFoot {
                foot
            }
        }
        .subtracting {
            // Cavities and screw holes come after the union, so nothing protrudes into them
            for socket in layout.beamSockets {
                socket.negativeBody
            }
            for rafter in layout.rafters {
                layout.negativeBody(of: rafter)
            }
            if let hole = layout.saddleScrewHole {
                hole
            }
        }
    }
}

/// Pieces of the roof and gable panels in a roof connector's slots, for use as background
/// reference geometry.
public struct InsertedRoofPanels: Geometry3D {
    public let configuration: RoofConnectorConfiguration
    public let length: Double
    public let width: Double
    public let height: Double

    /// - Parameters:
    ///   - length: How far each piece runs along its rafter.
    ///   - width: How far a roof panel piece reaches beside the rafter.
    ///   - height: How far a gable panel piece reaches below the rafter.
    public init(_ configuration: RoofConnectorConfiguration, length: Double, width: Double, height: Double) {
        self.configuration = configuration
        self.length = length
        self.width = width
        self.height = height
    }

    public var body: any Geometry3D {
        @Environment(\.tolerance) var tolerance
        let layout = RoofLayout(configuration: configuration, clearance: tolerance)
        let pieces = layout.rafters.flatMap { layout.panelPieces(for: $0, length: length, width: width, height: height) }
        Union {
            for piece in pieces {
                piece
            }
        }
    }
}

/// The stock in a roof connector, for use as background reference geometry: rafters, beams and
/// the box's top stock under the saddle.
public struct InsertedRoofStock: Geometry3D {
    public let configuration: RoofConnectorConfiguration
    public let rafterLength: Double
    public let beamLength: Double
    public let includesBoxStock: Bool

    /// Every piece reaches `length` out of its socket, including the box stock under the saddle.
    public init(_ configuration: RoofConnectorConfiguration, length: Double) {
        self.init(configuration, rafterLength: length, beamLength: length, includesBoxStock: true)
    }

    /// Separate lengths for rafters and beams; a length of 0 leaves that stock out.
    public init(_ configuration: RoofConnectorConfiguration, rafterLength: Double, beamLength: Double, includesBoxStock: Bool) {
        self.configuration = configuration
        self.rafterLength = rafterLength
        self.beamLength = beamLength
        self.includesBoxStock = includesBoxStock
    }

    public var body: any Geometry3D {
        @Environment(\.tolerance) var tolerance
        let layout = RoofLayout(configuration: configuration, clearance: tolerance)

        for piece in layout.stockPieces(rafterLength: rafterLength, beamLength: beamLength, includesBoxStock: includesBoxStock) {
            piece
        }
    }
}

extension RoofConnector {
    package static func previewConfiguration(_ kind: RoofConnectorKind) -> RoofConnectorConfiguration {
        RoofConnectorConfiguration(
            kind: kind,
            socket: PreviewDefaults.socket,
            socketDepth: PreviewDefaults.socketDepth,
            pitch: 30°,
            support: kind == .eave ? .saddle(SaddleOptions(hasScrew: true)) : .none,
            screw: PreviewDefaults.screw
        )
    }

    /// Ridge connector of an intermediate rafter pair at 30°, with its stock as reference.
    @GeometryBuilder3D
    package static var ridgePreview: any Geometry3D {
        let configuration = previewConfiguration(.ridge)
        RoofConnector(configuration)
            .adding { InsertedRoofStock(configuration, length: 50).inBackground() }
            .withTolerance(PreviewDefaults.clearance)
    }

    /// Gable connector at 30° with roof panel and gable panel slots, one beam arm towards +Y and
    /// the gable on −Y, with stock and panels as reference. The eave one stands on a corner shoe.
    package static func panelPreview(_ kind: RoofConnectorKind) -> any Geometry3D {
        let configuration = RoofConnectorConfiguration(
            kind: kind,
            socket: PreviewDefaults.socket,
            socketDepth: PreviewDefaults.socketDepth,
            pitch: 30°,
            beamArms: [.maxY],
            support: kind == .eave ? .cornerShoe(CornerShoeOptions(gableSide: .minY)) : .none,
            panels: RoofPanels(roofPanels: true, gableSide: .minY),
            screw: PreviewDefaults.screw
        )
        return RoofConnector(configuration)
            .adding {
                InsertedRoofStock(configuration, rafterLength: 50, beamLength: 50, includesBoxStock: false).inBackground()
                InsertedRoofPanels(configuration, length: 50, width: 50, height: 40).inBackground()
            }
            .withTolerance(PreviewDefaults.clearance)
    }

    /// Gable eave connector at 30° on a corner shoe, with one eave beam arm towards +Y.
    @GeometryBuilder3D
    package static var cornerShoePreview: any Geometry3D {
        let configuration = RoofConnectorConfiguration(
            kind: .eave,
            socket: PreviewDefaults.socket,
            socketDepth: PreviewDefaults.socketDepth,
            pitch: 30°,
            beamArms: [.maxY],
            support: .cornerShoe(CornerShoeOptions(gableSide: .minY)),
            screw: PreviewDefaults.screw
        )
        RoofConnector(configuration)
            .adding { InsertedRoofStock(configuration, length: 50).inBackground() }
            .withTolerance(PreviewDefaults.clearance)
    }

    /// Eave connector at 30° with saddle and saddle screw, with its stock as reference.
    @GeometryBuilder3D
    package static var eavePreview: any Geometry3D {
        let configuration = previewConfiguration(.eave)
        RoofConnector(configuration)
            .adding { InsertedRoofStock(configuration, length: 50).inBackground() }
            .withTolerance(PreviewDefaults.clearance)
    }
}
