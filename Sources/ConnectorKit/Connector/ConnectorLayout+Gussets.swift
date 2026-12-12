import Cadova

/// Gussets between perpendicular arms. See the `gussets` spec.
public extension ConnectorLayout {
    /// Rule: one gusset per pair of perpendicular arms, flush with the hub face along the third
    /// axis that has no arm (the − face if neither has one). A pair whose third axis has arms in
    /// both directions gets none, because a gusset in the middle would split the space between
    /// the arms. Each gusset ends at the socket ends; the overhang only makes its arc bulge.
    var gussets: [Gusset] {
        guard case .quarterDisc(let overhang) = configuration.gussets else { return [] }
        let thickness = dimensions.wallThickness

        return arms.perpendicularPairs.compactMap { first, second in
            let normal = first.axis.third(with: second.axis)
            guard !arms.hasArms(inBothDirectionsAlong: normal) else { return nil }

            // Flush with the − hub face, unless only the − side has an arm
            let normalHalf = hubLength(along: normal) / 2
            let slabStart = arms.hasArm(towards: DirectionalAxis(axis: normal, towards: .negative))
                ? normalHalf - thickness
                : -normalHalf

            let apex = Vector3D { axis in
                switch axis {
                case first.axis: -first.sign * hubLength(along: axis) / 2
                case second.axis: -second.sign * hubLength(along: axis) / 2
                default: slabStart
                }
            }
            let reach = max(hubLength(along: first.axis), hubLength(along: second.axis)) + configuration.socketDepth

            return Gusset(
                apex: apex,
                first: first,
                second: second,
                radius: reach + overhang,
                reach: reach,
                thickness: thickness
            )
        }
    }
}
