import Cadova

/// Channel open at the bottom that sits over a piece of stock running along Y, so a part rests on
/// it without screws and lifts off.
///
/// The two walls hang down from `top`, centered on x = 0, with `innerWidth` between them. A solid
/// `spacer` under `top` lowers the channel's ceiling, so the part above can sit higher than the
/// stock's top face.
public struct Saddle: Geometry3D {
    /// Extent along Y.
    public let length: ClosedRange<Double>
    /// Width of the channel: the stock plus the clearance.
    public let innerWidth: Double
    public let wallThickness: Double
    /// How far the walls reach down below the channel's ceiling.
    public let depth: Double
    /// Height of the saddle's top, where it joins the part above.
    public let top: Double
    /// Solid between `top` and the channel's ceiling.
    public let spacer: Double

    /// Height of the channel's ceiling, which rests on the stock.
    public var ceiling: Double { top - spacer }

    public init(length: ClosedRange<Double>, innerWidth: Double, wallThickness: Double, depth: Double, top: Double, spacer: Double = 0) {
        precondition(depth > 0, "A saddle needs some depth")
        self.length = length
        self.innerWidth = innerWidth
        self.wallThickness = wallThickness
        self.depth = depth
        self.top = top
        self.spacer = spacer
    }

    public var body: any Geometry3D {
        let inner = innerWidth / 2
        for side in [-1.0, 1.0] {
            BoundingBox3D(
                minimum: Vector3D(side < 0 ? -inner - wallThickness : inner, length.lowerBound, ceiling - depth),
                maximum: Vector3D(side < 0 ? -inner : inner + wallThickness, length.upperBound, top)
            ).solid
        }
        if spacer > 0 {
            BoundingBox3D(
                minimum: Vector3D(-inner, length.lowerBound, ceiling),
                maximum: Vector3D(inner, length.upperBound, top)
            ).solid
        }
    }
}

extension Saddle {
    /// Saddle under an eave connector with both eave beam arms, for the standard socket.
    @GeometryBuilder3D
    package static var preview: any Geometry3D {
        let dimensions = PreviewDefaults.socketDimensions
        let half = dimensions.outerWidth / 2 + PreviewDefaults.socketDepth
        Saddle(
            length: -half...half,
            innerWidth: dimensions.innerWidth,
            wallThickness: dimensions.wallThickness,
            depth: dimensions.stock.width / 2,
            top: -dimensions.outerWidth / 2,
            spacer: dimensions.wallThickness + dimensions.clearance / 2
        )
    }
}
