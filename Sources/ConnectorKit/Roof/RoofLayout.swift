import Cadova

/// Applies the roof rules to a ``RoofConnectorConfiguration``: where the rafters point and stop,
/// the beam sockets, the saddle and the screws. See the `roof-connectors` spec.
///
/// A rafter socket is a regular ``Socket`` along ±X, rotated about Y to the pitch, so two of its
/// faces stay parallel to the roof plane and the box sizing rules apply unchanged.
public struct RoofLayout: Sendable {
    public let configuration: RoofConnectorConfiguration
    public let clearance: Double
    public let dimensions: SocketDimensions

    public init(configuration: RoofConnectorConfiguration, clearance: Double) {
        self.configuration = configuration
        self.clearance = clearance
        self.dimensions = configuration.socket.dimensions(clearance: clearance)
    }

    /// The hub is a cube as large as the socket's outer size, like a box connector's hub.
    public var hubSize: Double { dimensions.outerWidth }

    public var pitch: Angle { configuration.pitch }

    // MARK: - Rafters

    /// A rafter socket in its own frame, along ±X, and the rotation about Y that tilts it to the
    /// pitch.
    public struct Rafter: Sendable, Hashable {
        public let direction: DirectionalAxis<D3>
        public let rotation: Angle

        /// Direction the rafter points in, away from the hub.
        public var vector: Vector3D {
            let x = direction.sign
            // Rotation about Y: x' = x·cos + z·sin, z' = −x·sin + z·cos, with z = 0
            return Vector3D(x * cos(rotation), 0, -x * sin(rotation))
        }
    }

    /// Rule: a ridge connector has a rafter on each side, both sloping down; an eave connector has
    /// one rafter rising towards −X. Turned 180° about Z, the same eave part fits the other eave.
    public var rafters: [Rafter] {
        switch configuration.kind {
        case .ridge: [Rafter(direction: .maxX, rotation: pitch), Rafter(direction: .minX, rotation: -pitch)]
        case .eave: [Rafter(direction: .minX, rotation: pitch)]
        }
    }

    /// Rule: at the ridge, the larger of half the hub and half the outer size times tan(pitch);
    /// below that the two rafter sockets would cross the center plane and run into each other.
    public var ridgeStopDistance: Double {
        max(hubSize / 2, dimensions.outerWidth / 2 * tan(pitch))
    }

    /// Rule: at the eave, the rafter stops at the hub like box stock.
    public var eaveStopDistance: Double { hubSize / 2 }

    /// Where this connector's rafters stop, measured from its center along the rafter.
    public var stopDistance: Double {
        configuration.kind == .ridge ? ridgeStopDistance : eaveStopDistance
    }

    /// Outer shape of a rafter socket, solid back to the hub center so the hub backs the whole end
    /// of the rafter, with its panel slots. Socket and slots are rotated together, so the faces
    /// where the slot walls stand on the socket stay coincident.
    public func outline(of rafter: Rafter) -> any Geometry3D {
        let socket = Socket(dimensions: dimensions, depth: stopDistance + configuration.socketDepth, direction: rafter.direction)
        let slots = panelSlots(for: rafter)
        let tilted = socket.outline
            .adding {
                for slot in slots {
                    slot
                }
            }
            .rotated(y: rafter.rotation)
        guard configuration.kind == .eave, gableSide != nil else { return tilted }
        // Near the hub the gable slot's walls would reach below the hub's underside, into the box
        // corner the eave connector stands on
        return tilted.intersecting { aboveHubUnderside }
    }

    /// Everything above the hub's underside, the plane the eave connector stands on.
    var aboveHubUnderside: any Geometry3D {
        let reach = 2 * (hubSize + stopDistance + configuration.socketDepth + panelSizing.slotDepth)
        return BoundingBox3D(minimum: Vector3D(-reach, -reach, -hubSize / 2), maximum: Vector3D(reach, reach, reach)).solid
    }

    /// Cavity and screw holes of a rafter socket. Screws go on the underside, towards the inside
    /// of the roof.
    public func negativeBody(of rafter: Rafter) -> any Geometry3D {
        let socket = socket(for: rafter)
        let end = rafter.direction.sign * (socket.start + socket.depth)
        let half = dimensions.innerWidth / 2
        // The opening continues 1 past the socket end. Outline and cavity are rotated separately,
        // so their end faces no longer coincide exactly and the cavity could stay closed.
        let opening = BoundingBox3D { axis in
            axis == .x ? min(end, end + rafter.direction.sign)...max(end, end + rafter.direction.sign) : -half...half
        }.solid
        return socket.negativeBody
            .adding { opening }
            .rotated(y: rafter.rotation)
    }

    /// The rafter socket from the stop, in its own frame before the rotation.
    func socket(for rafter: Rafter) -> Socket {
        Socket(
            dimensions: dimensions,
            depth: configuration.socketDepth,
            direction: rafter.direction,
            start: stopDistance,
            screw: configuration.screw,
            screwPlacements: screwPlacements(on: .minZ).map { placement in
                var centered = placement
                centered.offset = rafterScrewOffset
                return centered
            }
        )
    }

    // MARK: - Hub and beams

    public var hub: Hub { Hub(size: Vector3D(hubSize, hubSize, hubSize)) }

    /// Rule: screws in beam sockets go towards the inside of the roof: under the ridge beam, and
    /// on the −X side of the eave beam, because the saddle is underneath it.
    public var beamScrewSide: DirectionalAxis<D3> {
        configuration.kind == .ridge ? .minZ : .minX
    }

    /// Beam sockets along Y; the beam stops at the hub like box stock.
    public var beamSockets: [Socket] {
        configuration.beamArms.map { direction in
            Socket(
                dimensions: dimensions,
                depth: configuration.socketDepth,
                direction: direction,
                start: hubSize / 2,
                screw: configuration.screw,
                screwPlacements: screwPlacements(on: beamScrewSide)
            )
        }
    }

    /// Extent of the connector along Y: the hub and the beam sockets.
    public var lengthAlongBeam: ClosedRange<Double> {
        let half = hubSize / 2
        let lower = configuration.beamArms.contains(.minY) ? half + configuration.socketDepth : half
        let upper = configuration.beamArms.contains(.maxY) ? half + configuration.socketDepth : half
        return -lower...upper
    }

    func screwPlacements(on side: DirectionalAxis<D3>) -> [ScrewPlacement] {
        guard configuration.screw != nil, configuration.screwsPerArm > 0 else { return [] }
        return ScrewPlacement.evenPositions(count: configuration.screwsPerArm).map {
            ScrewPlacement(side: side, position: $0)
        }
    }

    // MARK: - Supports

    var saddleOptions: SaddleOptions? {
        guard configuration.kind == .eave, case .saddle(let options) = configuration.support else { return nil }
        return options
    }

    var cornerShoeOptions: CornerShoeOptions? {
        guard configuration.kind == .eave, case .cornerShoe(let options) = configuration.support else { return nil }
        return options
    }

    /// How far the saddle reaches down below its ceiling: half the stock size unless set.
    public var saddleDepth: Double {
        saddleOptions?.depth ?? dimensions.stock.width / 2
    }

    /// Rule: the saddle's ceiling lies half the hub minus half the stock below the hub, so the hub
    /// sits as high as the top of the box's corner connectors, like an eave connector on a corner
    /// shoe; every eave connector of a roof then sits at the same height.
    public var saddleSpacer: Double {
        hubSize / 2 - dimensions.stock.width / 2
    }

    /// Rule: only an eave connector has a saddle, centered under the hub and running along the
    /// whole connector, so its outer face is flush with the outside of the box's corners.
    public var saddle: Saddle? {
        guard saddleOptions != nil else { return nil }
        return Saddle(
            length: lengthAlongBeam,
            innerWidth: dimensions.innerWidth,
            wallThickness: dimensions.wallThickness,
            depth: saddleDepth,
            top: -hubSize / 2,
            spacer: saddleSpacer
        )
    }

    /// Rule: the saddle screw goes through the outer (+X) wall, centered along the saddle and
    /// halfway down the channel, because that wall can be reached with the roof in place.
    public var saddleScrewCenter: Vector3D? {
        guard let saddle, saddleOptions?.hasScrew == true, configuration.screw != nil else { return nil }
        return Vector3D(saddle.innerWidth / 2 + saddle.wallThickness, 0, saddle.ceiling - saddle.depth / 2)
    }

    /// How far the corner shoe's walls reach down: half the stock size unless set.
    public var cornerShoeDepth: Double {
        cornerShoeOptions?.depth ?? dimensions.stock.width / 2
    }

    /// Rule: an eave connector on a box's top corner stands on the corner's flat top, centered
    /// above it, so its gable rafter is flush with the box's end. Walls half the clearance outside
    /// the corner's +X face and its face on the gable side hold it; they hang only under the hub
    /// and the eave beam socket, where there is material above them.
    public var cornerShoe: CornerShoe? {
        guard let options = cornerShoeOptions else { return nil }
        return CornerShoe(
            faceDistance: hubSize / 2,
            gap: dimensions.clearance / 2,
            wallThickness: dimensions.wallThickness,
            depth: cornerShoeDepth,
            top: -hubSize / 2,
            gableSide: options.gableSide,
            lengthAlongY: lengthAlongBeam,
            lengthAlongX: -hubSize / 2...hubSize / 2
        )
    }

    var saddleScrewHole: (any Geometry3D)? {
        guard let center = saddleScrewCenter, let screw = configuration.screw else { return nil }
        return ScrewHole(screw: screw, wallThickness: dimensions.wallThickness)
            .rotated(from: .up, to: DirectionalAxis<D3>.minX.direction)
            .translated(center)
    }

    // MARK: - Reference stock

    /// The stock in the connector, each piece reaching `length` out of its socket, plus the box's
    /// top stock under the saddle.
    public func stockPieces(length: Double) -> [any Geometry3D] {
        stockPieces(rafterLength: length, beamLength: length, includesBoxStock: true)
    }

    /// The stock in the connector: rafters reaching `rafterLength` and beams `beamLength` out of
    /// their sockets, and optionally the box's stock under the saddle or in a box corner. A length
    /// of 0 leaves that stock out.
    public func stockPieces(rafterLength: Double, beamLength: Double, includesBoxStock: Bool) -> [any Geometry3D] {
        let length = rafterLength
        let half = dimensions.stock.width / 2
        let rafterPieces: [any Geometry3D] = rafterLength <= 0 ? [] : rafters.map { rafter in
            BoundingBox3D { axis in
                axis == .x ? rafter.direction.span(from: rafter.direction.sign * stopDistance, length: length) : -half...half
            }
            .solid
            .rotated(y: rafter.rotation)
        }
        let beamPieces: [any Geometry3D] = beamLength <= 0 ? [] : configuration.beamArms.map { direction in
            BoundingBox3D { axis in
                axis == .y ? direction.span(from: direction.sign * hubSize / 2, length: beamLength) : -half...half
            }.solid
        }
        var boxPieces: [any Geometry3D] = []
        if includesBoxStock, let saddle {
            let top = saddle.ceiling
            boxPieces.append(BoundingBox3D(
                minimum: Vector3D(-half, saddle.length.lowerBound - length, top - dimensions.stock.width),
                maximum: Vector3D(half, saddle.length.upperBound + length, top)
            ).solid)
        }
        if includesBoxStock {
            boxPieces += boxCornerStockPieces(length: max(rafterLength, beamLength))
        }
        return rafterPieces + beamPieces + boxPieces
    }

    // MARK: - Cut lengths

    /// Horizontal distance from an eave connector's center to the ridge center for a box of
    /// `boxWidth`: the eave center sits above the box's side stock, half a hub inside its outer face.
    func eaveToRidgeRun(boxWidth: Double) -> Double {
        boxWidth / 2 - hubSize / 2
    }

    /// Rule: the rafter axis runs through both connector centers, so a rafter is cut to that
    /// distance minus the stop at each end.
    public func rafterCutLength(boxWidth: Double) -> Double {
        eaveToRidgeRun(boxWidth: boxWidth) / cos(pitch) - ridgeStopDistance - eaveStopDistance
    }

    /// Height of the ridge connector's center above the eave connectors' centers.
    public func ridgeHeight(boxWidth: Double) -> Double {
        eaveToRidgeRun(boxWidth: boxWidth) * tan(pitch)
    }

    /// How far the roof rises above the top of the box's corner connectors: the eave connectors'
    /// hubs stand on that height, so the ridge connector ends the ridge height plus one hub above it.
    public func roofHeight(boxWidth: Double) -> Double {
        ridgeHeight(boxWidth: boxWidth) + hubSize
    }
}
