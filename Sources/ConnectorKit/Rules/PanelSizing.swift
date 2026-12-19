/// Sizes of a panel and its slot, shared by box and roof connectors so their slots can't drift
/// apart. See the `panel-slots` spec.
public struct PanelSizing: Sendable, Hashable {
    /// Panel thickness that applies: half the socket's outer size unless set, never more than the
    /// stock size, so the slot is never wider than the socket face.
    public let panelThickness: Double
    /// How far the walls stand out of the face: half the stock size unless set.
    public let slotDepth: Double
    /// Inner width of the slot: the panel plus the clearance.
    public let slotWidth: Double
    /// Slot walls are as thick as the socket wall.
    public let wallThickness: Double

    public init(dimensions: SocketDimensions, panelThickness: Double?, slotDepth: Double?) {
        self.panelThickness = min(panelThickness ?? dimensions.outerWidth / 2, dimensions.stock.width)
        self.slotDepth = slotDepth ?? dimensions.stock.width / 2
        self.slotWidth = self.panelThickness + dimensions.clearance
        self.wallThickness = dimensions.wallThickness
    }
}

public extension PanelSizing {
    /// Position of a screw across a face with a slot, measured from the face's center towards the
    /// slot's flush edge (`flushSign` +1) or away from it (−1).
    ///
    /// Rule: the screw goes in the middle of the wider of the face's two parts: the slot, or the
    /// free part from the slot's inner wall to the opposite edge; the slot on a tie. A thin panel's
    /// slot is too narrow for the countersink, while the free part beside it then has room.
    static func screwOffset(faceWidth: Double, slotWidth: Double, wallThickness: Double, flushSign: Double) -> Double {
        let freeWidth = faceWidth - 2 * wallThickness - slotWidth
        return slotWidth >= freeWidth
            ? flushSign * (faceWidth / 2 - wallThickness - slotWidth / 2)
            : -flushSign * (wallThickness + slotWidth / 2)
    }
}

