import Cadova

/// Two walls hanging down from `top` around two outer faces of a box corner below: one beyond the
/// corner's +X face, one beyond its face on `gableSide` (−Y or +Y). They hold a part standing on the
/// corner, so it can't slide outwards but lifts off. A collar above `top`, twice as high as the walls
/// are thick so the joint isn't a weak spot, bridges the gap from the corner's faces to the walls and joins them to the part above,
/// whose sides lie in the corner's face planes.
public struct CornerShoe: Geometry3D {
    /// Distance from the corner's center to its outer faces.
    public let faceDistance: Double
    /// Gap between a wall and the face it holds: half the clearance.
    public let gap: Double
    public let wallThickness: Double
    /// How far the walls reach down from `top`.
    public let depth: Double
    public let top: Double
    public let gableSide: DirectionalAxis<D3>
    /// Extent of the +X wall along Y, before it is extended to meet the gable wall.
    public let lengthAlongY: ClosedRange<Double>
    /// Extent of the gable wall along X, before it is extended to meet the +X wall.
    public let lengthAlongX: ClosedRange<Double>

    public init(
        faceDistance: Double,
        gap: Double,
        wallThickness: Double,
        depth: Double,
        top: Double,
        gableSide: DirectionalAxis<D3>,
        lengthAlongY: ClosedRange<Double>,
        lengthAlongX: ClosedRange<Double>
    ) {
        precondition(gableSide.axis == .y, "The gable side is −Y or +Y")
        precondition(depth > 0, "A corner shoe needs some depth")
        self.faceDistance = faceDistance
        self.gap = gap
        self.wallThickness = wallThickness
        self.depth = depth
        self.top = top
        self.gableSide = gableSide
        self.lengthAlongY = lengthAlongY
        self.lengthAlongX = lengthAlongX
    }

    /// Height of the collar above `top`: twice the wall thickness, so the joint between walls and
    /// the part above isn't a weak spot.
    public var collarHeight: Double { 2 * wallThickness }

    /// Distance from the corner's center to the outside of the walls.
    public var outerDistance: Double { faceDistance + gap + wallThickness }

    /// The shoe with walls on +X and the gable side. The footprint ends at the corner's faces on
    /// those sides and follows `lengthAlongX` and `lengthAlongY` on the others.
    public var shoe: Shoe {
        let y = gableSide.sign < 0
            ? -faceDistance...lengthAlongY.upperBound
            : lengthAlongY.lowerBound...faceDistance
        return Shoe(
            footprintX: lengthAlongX.lowerBound...faceDistance,
            footprintY: y,
            walls: [.maxX, gableSide],
            gap: gap,
            wallThickness: wallThickness,
            depth: depth,
            top: top
        )
    }

    public var body: any Geometry3D {
        shoe
    }
}

extension CornerShoe {
    /// Corner shoe under a gable eave connector at the −Y end, for the standard socket.
    @GeometryBuilder3D
    package static var preview: any Geometry3D {
        let dimensions = PreviewDefaults.socketDimensions
        let half = dimensions.outerWidth / 2
        CornerShoe(
            faceDistance: half,
            gap: dimensions.clearance / 2,
            wallThickness: dimensions.wallThickness,
            depth: dimensions.stock.width / 2,
            top: -half,
            gableSide: .minY,
            lengthAlongY: -half...(half + PreviewDefaults.socketDepth),
            lengthAlongX: -half...half
        )
    }
}
