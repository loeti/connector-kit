/// Explains in words how long to cut the rafters and beams of a gable roof for a box of a given
/// width, so the roof can be cut without measuring the model.
public struct RoofCutLengthReport: Sendable {
    public let layout: RoofLayout
    /// Width of the box under the roof, measured over its outside.
    public let boxWidth: Double
    /// Height of the box over its connectors, for a gable wall that continues as the box end wall.
    public let boxHeight: Double?

    public init(layout: RoofLayout, boxWidth: Double, boxHeight: Double? = nil) {
        self.layout = layout
        self.boxWidth = boxWidth
        self.boxHeight = boxHeight
    }

    public var text: String {
        let format = CutLengthReport.format
        var lines = [
            "Cut lengths for a gable roof with a pitch of \(format(layout.pitch.degrees))°:",
            "Rafters are cut square. They stop \(format(layout.ridgeStopDistance)) mm from the ridge connector's center and \(format(layout.eaveStopDistance)) mm from the eave connector's center.",
            "On a box \(format(boxWidth)) mm wide over its outside, with the eave connectors on its top side: cut the rafters to \(format(layout.rafterCutLength(boxWidth: boxWidth))) mm. The ridge center is \(format(layout.ridgeHeight(boxWidth: boxWidth))) mm above the eave centers, and the roof rises \(format(layout.roofHeight(boxWidth: boxWidth))) mm above the top of the box's corner connectors.",
            "Ridge and eave beams: measured over the outside of the gable connectors, cut each beam \(format(layout.hubSize)) mm shorter at each end, or \(format(layout.hubSize / 2)) mm at a connector the length is measured to the center of. With corner shoes at the gables, the roof is as long as the box.",
        ]
        if layout.boxCornerOptions != nil {
            lines.append("Box corner: cut the post and the box's top stock like at a box's top corner, \(format(layout.hubSize)) mm shorter at this end, measured over the connectors.")
        }
        if let sizing = layout.eaveWallSizing {
            lines.append("Side wall: its top edge goes into the slot under the eave beam, so cut it to the box height over the connectors less \(format(layout.hubSize)) mm, one hub taller than a wall between the box's top and bottom stock; along the eave, cut it like the eave beam. The slots take a panel \(format(sizing.panelThickness)) mm thick.")
        }
        let panels = layout.configuration.panels
        if panels.roofPanels {
            lines.append("Roof panels: \(format(layout.roofPanelLength(boxWidth: boxWidth))) mm along the rafters; across them, cut each panel like the beams between its rafter pairs. The slots take panels \(format(layout.roofPanelSizing.panelThickness)) mm thick.")
        }
        if layout.continuesGableWall, let boxHeight {
            let wallExtension = layout.gableWallExtension(boxHeight: boxHeight)
            lines.append("Gable and end wall: one panel, a pentagon \(format(layout.gablePanelBase(boxWidth: boxWidth))) mm across its base and \(format(layout.gablePanelHeight(boxWidth: boxWidth) + wallExtension)) mm high, with vertical edges of \(format(layout.gablePanelEdge + wallExtension)) mm, for a box \(format(boxHeight)) mm high over its connectors. Its sloped edges go into the rafters, its vertical edges into the posts and its base into the lower corners. The slots take a panel \(format(layout.gablePanelSizing.panelThickness)) mm thick.")
        } else if panels.gableSide != nil {
            lines.append("Gable panel: a pentagon \(format(layout.gablePanelBase(boxWidth: boxWidth))) mm across its base and \(format(layout.gablePanelHeight(boxWidth: boxWidth))) mm high, with vertical edges of \(format(layout.gablePanelEdge)) mm at the eaves and its sloped edges along the rafters. The slots take a panel \(format(layout.gablePanelSizing.panelThickness)) mm thick.")
        }
        return lines.joined(separator: "\n")
    }
}
