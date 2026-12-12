import Cadova

/// Sockets and screws. Rules: every arm is a socket that starts at the hub face; screws go on the
/// faces along the arm in a fixed order of preference. See the `screws` spec.
public extension ConnectorLayout {
    /// Faces tried in this order when an arm doesn't specify where its screws go:
    /// the top first, then the faces towards the back and right, then the rest.
    static let screwSidePreference: [DirectionalAxis<D3>] = [.maxZ, .maxY, .maxX, .minY, .minX, .minZ]

    var sockets: [Socket] {
        configuration.arms.map { arm in
            Socket(
                dimensions: dimensions,
                depth: configuration.socketDepth,
                direction: arm.direction,
                start: hubLength(along: arm.direction.axis) / 2,
                screw: configuration.screw,
                screwPlacements: screwPlacements(for: arm)
            )
        }
    }

    /// Faces of an arm that can take a screw, in order of preference: every face along the arm.
    /// Gussets don't block a face, because they sit flush with a hub face and only touch the edge
    /// of a socket face.
    func screwSides(for arm: Arm) -> [DirectionalAxis<D3>] {
        Self.screwSidePreference.filter { $0.axis != arm.direction.axis }
    }

    func automaticScrewSide(for arm: Arm) -> DirectionalAxis<D3>? {
        screwSides(for: arm).first
    }

    func screwPlacements(for arm: Arm) -> [ScrewPlacement] {
        arm.screws ?? screwPlacements(on: screwSides(for: arm))
    }

    /// The hub seen as a socket along the pass-through axis. Rule: in a connector without arms
    /// (a reducing sleeve) nothing else holds the stock that runs through, so the hub gets screws
    /// of its own. With arms, a valid pass-through has arms on both sides that hold it.
    var passThroughHubSocket: Socket? {
        guard arms.isEmpty, let axis = passThroughAxis, let hub else { return nil }
        let direction = DirectionalAxis<D3>(axis: axis, towards: .positive)

        return Socket(
            dimensions: dimensions,
            depth: hub.size[axis],
            direction: direction,
            start: -hub.size[axis] / 2,
            screw: configuration.screw,
            screwPlacements: screwPlacements(on: screwSides(for: Arm(direction)))
        )
    }
}

extension ConnectorLayout {
    /// Rule: screws alternate between the preferred face and the face opposite it (if that one is
    /// free too), spread evenly along the socket so that screws from opposite sides don't meet.
    func screwPlacements(on candidates: [DirectionalAxis<D3>]) -> [ScrewPlacement] {
        let count = configuration.screwsPerArm
        guard count > 0, let preferred = candidates.first else { return [] }

        let sides = candidates.contains(preferred.opposite) ? [preferred, preferred.opposite] : [preferred]
        return ScrewPlacement.evenPositions(count: count).enumerated().map { index, position in
            ScrewPlacement(side: sides[index % sides.count], position: position)
        }
    }
}
