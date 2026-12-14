/// Explains in words how long to cut the rafters and beams of a gable roof for a box of a given
/// width, so the roof can be cut without measuring the model.
public struct RoofCutLengthReport: Sendable {
    public let layout: RoofLayout
    /// Width of the box under the roof, measured over its outside.
    public let boxWidth: Double

    public init(layout: RoofLayout, boxWidth: Double) {
        self.layout = layout
        self.boxWidth = boxWidth
    }

    public var text: String {
        let format = CutLengthReport.format
        var lines = [
            "Cut lengths for a gable roof with a pitch of \(format(layout.pitch.degrees))°:",
            "Rafters are cut square. They stop \(format(layout.ridgeStopDistance)) mm from the ridge connector's center and \(format(layout.eaveStopDistance)) mm from the eave connector's center.",
            "On a box \(format(boxWidth)) mm wide over its outside, with the eave connectors on its top side: cut the rafters to \(format(layout.rafterCutLength(boxWidth: boxWidth))) mm. The ridge center is \(format(layout.ridgeHeight(boxWidth: boxWidth))) mm above the eave centers, and the roof rises \(format(layout.roofHeight(boxWidth: boxWidth))) mm above the top of the box's corner connectors.",
            "Ridge and eave beams: measured over the outside of the gable connectors, cut each beam \(format(layout.hubSize)) mm shorter at each end, or \(format(layout.hubSize / 2)) mm at a connector the length is measured to the center of. With corner shoes at the gables, the roof is as long as the box.",
        ]
        let panels = layout.configuration.panels
        if panels.roofPanels {
            lines.append("Roof panels: \(format(layout.roofPanelLength(boxWidth: boxWidth))) mm along the rafters; across them, cut each panel like the beams between its rafter pairs. The slots take panels \(format(layout.roofPanelSizing.panelThickness)) mm thick.")
        }
        if panels.gableSide != nil {
            lines.append("Gable panel: a pentagon \(format(layout.gablePanelBase(boxWidth: boxWidth))) mm across its base and \(format(layout.gablePanelHeight(boxWidth: boxWidth))) mm high, with vertical edges of \(format(layout.gablePanelEdge)) mm at the eaves and its sloped edges along the rafters. The slots take a panel \(format(layout.gablePanelSizing.panelThickness)) mm thick.")
        }
        return lines.joined(separator: "\n")
    }
}
