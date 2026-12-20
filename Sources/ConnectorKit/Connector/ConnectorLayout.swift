import Cadova

/// Resolves a ``ConnectorConfiguration`` into concrete components: hub, sockets, gussets and
/// the openings for the stock. The hub is centered at the origin.
///
/// The rules are grouped by topic, one extension per file:
/// - this file: arms, pass-through, hub and the connector's extent
/// - `ConnectorLayout+Sockets.swift`: sockets and screws
/// - `ConnectorLayout+Gussets.swift`: gussets
/// - `ConnectorLayout+CutLengths.swift`: where the stock ends, for cutting it to length
/// - `ConnectorLayout+Stock.swift`: the inserted stock as reference geometry
/// - `ConnectorLayout+PanelSlots.swift`: panel slots on straight connectors
/// - `ConnectorLayout+Shoe.swift`: the shoe under a connector that stands on another
public struct ConnectorLayout: Sendable {
    public let configuration: ConnectorConfiguration
    public let dimensions: SocketDimensions
    public let arms: ArmSet

    public init(configuration: ConnectorConfiguration, clearance: Double) {
        self.configuration = configuration
        self.dimensions = configuration.socket.dimensions(clearance: clearance)
        self.arms = ArmSet(configuration.arms)
    }
}

// MARK: - Pass-through

public extension ConnectorLayout {
    /// The pass-through axis that applies. Rule: stock only runs through along an axis with arms in
    /// both directions, so sockets guide it on both sides, or along any axis of a connector without
    /// arms (a reducing sleeve). Any other configured axis is ignored.
    var passThroughAxis: Axis3D? {
        guard let axis = configuration.passThroughAxis else { return nil }
        return arms.isEmpty || arms.hasArms(inBothDirectionsAlong: axis) ? axis : nil
    }

    /// The configured pass-through axis if it was ignored, so the user can be told why.
    var ignoredPassThroughAxis: Axis3D? {
        passThroughAxis == nil ? configuration.passThroughAxis : nil
    }
}

// MARK: - Hub and extent

public extension ConnectorLayout {
    /// The axis shared by all arms, if they all lie on one axis and the connector doesn't keep its
    /// hub anyway.
    var straightAxis: Axis3D? { configuration.keepsHub ? nil : arms.straightAxis }

    /// Size of the hub along an axis. Rule: a straight connector has no hub, only the stop lip,
    /// or nothing at all if the stock passes through. Otherwise the hub is a cube as wide as a socket.
    func hubLength(along axis: Axis3D) -> Double {
        guard axis == straightAxis else { return dimensions.outerWidth }
        return passThroughAxis == axis ? 0 : configuration.stopLip.thickness
    }

    var hub: Hub? {
        let size = Vector3D { hubLength(along: $0) }
        return size.x > 0 && size.y > 0 && size.z > 0 ? Hub(size: size) : nil
    }

    /// Openings through the hub: the full stock cross-section along the pass-through axis, or the
    /// opening of the stop lip in a straight connector.
    var hubOpenings: [any Geometry3D] {
        let openings: [(axis: Axis3D, width: Double)] = [
            passThroughAxis.map { ($0, dimensions.innerWidth) },
            straightAxis.flatMap { axis in
                passThroughAxis == axis
                    ? nil
                    : (axis, dimensions.innerWidth - 2 * configuration.stopLip.protrusion)
            },
        ].compactMap { $0 }

        return openings.map { opening in
            let length = hubLength(along: opening.axis)
            return BoundingBox3D { axis in
                axis == opening.axis ? -length / 2...length / 2 : -opening.width / 2...opening.width / 2
            }.solid
        }
    }

    /// Extent of the hub and the sockets along an axis: the hub, plus the socket depth on each
    /// side that has an arm.
    func extent(along axis: Axis3D) -> ClosedRange<Double> {
        let half = hubLength(along: axis) / 2
        let depth = configuration.socketDepth
        let lower = arms.hasArm(towards: DirectionalAxis(axis: axis, towards: .negative)) ? half + depth : half
        let upper = arms.hasArm(towards: DirectionalAxis(axis: axis, towards: .positive)) ? half + depth : half
        return -lower...upper
    }
}
