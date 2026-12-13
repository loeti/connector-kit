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
