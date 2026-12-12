import Cadova

/// Where the stock ends inside a connector, so it can be cut to length from frame dimensions
/// measured over the connectors. See the `cut-lengths` spec.
public extension ConnectorLayout {
    /// Stock is cut to whole millimetres at best, so smaller deductions count as zero.
    static let cuttingTolerance = 1.0

    /// Where a frame dimension is measured to at a connector.
    enum Reference: Sendable {
        /// Over the outside of the connector.
        case outerFace
        /// To the connector's center, such as for a tee within a side.
        case center
    }

    /// Distance from the connector's center to the end of the stock in an arm: half the hub
    /// (or half the stop lip). `nil` if the stock passes through along the arm's axis.
    func stopDistance(for arm: Arm) -> Double? {
        guard passThroughAxis != arm.direction.axis else { return nil }
        return hubLength(along: arm.direction.axis) / 2
    }

    /// Distance from the connector's outer face opposite an arm to the end of the stock in that
    /// arm: the whole hub. `nil` if the opposite direction has an arm (there is no outer face) or
    /// the stock passes through.
    func outerOffset(for arm: Arm) -> Double? {
        guard let stop = stopDistance(for: arm), !arms.hasArm(towards: arm.direction.opposite) else { return nil }
        return stop + hubLength(along: arm.direction.axis) / 2
    }

    /// Length to subtract from a frame dimension at this end of a stock. Rule: deductions below
    /// the cutting tolerance count as zero, which makes the stop lip of an extension free.
    func cutDeduction(for arm: Arm, measuredTo reference: Reference) -> Double? {
        let deduction = switch reference {
        case .outerFace: outerOffset(for: arm)
        case .center: stopDistance(for: arm)
        }
        return deduction.map { $0 < Self.cuttingTolerance ? 0 : $0 }
    }
}
