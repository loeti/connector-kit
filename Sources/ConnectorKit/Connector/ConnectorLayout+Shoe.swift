import Cadova

/// Shoe under a box connector, so it stands on the connector below. See the `connector-shoes` spec.
public extension ConnectorLayout {
    /// Rule: a connector only stands on its bottom with arms and without an arm or a panel slot
    /// towards −Z, where the connector below sits. A wall only goes on a side face (±X, ±Y)
    /// without an arm or a panel slot, because the stock or the panel leaves the connector there.
    var shoeWalls: Set<DirectionalAxis<D3>> {
        guard let options = configuration.shoe, !arms.isEmpty else { return [] }
        let slotFaces = sideFaceSlotFaces
        guard !arms.hasArm(towards: .minZ), !slotFaces.contains(.minZ) else { return [] }
        return options.walls.filter { $0.axis != .z && !arms.hasArm(towards: $0) && !slotFaces.contains($0) }
    }

    /// How far the shoe's walls reach down: half the stock size unless set.
    var shoeDepth: Double {
        configuration.shoe?.depth ?? dimensions.stock.width / 2
    }

    /// Rule: socket-thick walls half the clearance outside the connector's faces, hanging down from
    /// its bottom and running along its whole extent on their face, so a connector of the same
    /// socket below fits between them like stock in a socket.
    var shoe: Shoe? {
        let walls = shoeWalls
        guard !walls.isEmpty else { return nil }
        return Shoe(
            footprintX: extent(along: .x),
            footprintY: extent(along: .y),
            walls: walls,
            gap: dimensions.clearance / 2,
            wallThickness: dimensions.wallThickness,
            depth: shoeDepth,
            top: extent(along: .z).lowerBound
        )
    }
}
