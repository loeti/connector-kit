import Cadova

/// The inserted stock, as reference geometry.
public extension ConnectorLayout {
    /// The inserted stock, as a reference for display and fit tests. Each piece butts against
    /// the hub (or runs through it along the pass-through axis) and sticks out `length`.
    func stockPieces(length: Double) -> [any Geometry3D] {
        let half = dimensions.stock.width / 2
        let pieces = configuration.arms.map { arm in
            let start = arm.direction.sign * hubLength(along: arm.direction.axis) / 2
            return BoundingBox3D { axis in
                axis == arm.direction.axis ? arm.direction.span(from: start, length: length) : -half...half
            }.solid
        }
        let throughPiece = passThroughAxis.map { passAxis in
            let hubHalf = hubLength(along: passAxis) / 2
            return BoundingBox3D { $0 == passAxis ? -hubHalf...hubHalf : -half...half }.solid
        }
        return pieces + [throughPiece].compactMap { $0 }
    }
}
