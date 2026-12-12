import Cadova

/// The arms of a connector, with the questions the layout rules ask about their arrangement.
///
/// Rules about pass-through, gussets, cut lengths and panel slots all depend on which directions
/// have arms. Asking here keeps those rules readable and answers each question the same way.
public struct ArmSet: Sendable {
    public let arms: [Arm]

    public init(_ arms: [Arm]) {
        self.arms = arms
    }

    public var isEmpty: Bool { arms.isEmpty }

    public var directions: [DirectionalAxis<D3>] { arms.map(\.direction) }

    /// The axis shared by all arms, if they all lie on one axis.
    public var straightAxis: Axis3D? {
        let axes = Set(directions.map(\.axis))
        return axes.count == 1 ? axes.first : nil
    }

    public func hasArm(towards direction: DirectionalAxis<D3>) -> Bool {
        directions.contains(direction)
    }

    public func hasArms(inBothDirectionsAlong axis: Axis3D) -> Bool {
        hasArm(towards: DirectionalAxis(axis: axis, towards: .positive))
            && hasArm(towards: DirectionalAxis(axis: axis, towards: .negative))
    }

    /// Every pair of perpendicular arms, each pair once.
    public var perpendicularPairs: [(DirectionalAxis<D3>, DirectionalAxis<D3>)] {
        directions.indices.flatMap { i in
            directions[(i + 1)...]
                .filter { $0.axis != directions[i].axis }
                .map { (directions[i], $0) }
        }
    }
}
