import Cadova
import ConnectorKit

await Project {
    Metadata(
        title: "Connector Kit",
        description: "Parametric, printable parts built from reusable sizing rules."
    )

    await Model("Connector") {
        let parameters = ConnectorParameters.read()

        switch parameters.shape {
        case .box(let configuration):
            let layout = ConnectorLayout(configuration: configuration, clearance: parameters.clearance)
            Metadata(
                title: "Connector",
                description: description(
                    "Joins square stock with sockets along any of the six axis directions. Each socket wall follows the sizing rule, never going below the minimum thickness." + (layout.shoe == nil ? "" : " The shoe stands on the connector below, such as the top corner of a box under a stacked box, so the box above lifts off. It adds no height."),
                    notes: [layout.ignoredPassThroughAxis.map { CutLengthReport.ignoredPassThroughNote(for: $0) }].compactMap { $0 },
                    cutLengths: parameters.showsCutLengths ? CutLengthReport(layout: layout).text : nil
                )
            )
        case .roof(let configuration, let box):
            let layout = RoofLayout(configuration: configuration, clearance: parameters.clearance)
            Metadata(
                title: "Connector",
                description: description(
                    configuration.kind == .ridge ? "Joins two rafters of a gable roof at the ridge, with the ridge beam along Y." : "Joins a rafter of a gable roof to the eave beam along Y. Turned 180° about Z, the same part fits the other eave. " + eaveSupportSentence(configuration.support),
                    cutLengths: box.map { RoofCutLengthReport(layout: layout, boxWidth: $0.width, boxHeight: $0.height).text }
                )
            )
        }
        ParametricConnector(parameters: parameters)
    }
}

/// The model's description: what the connector does, and the cut lengths while they are shown.
/// Without them, notes about ignored parameters still appear, which the report otherwise starts
/// with, and a hint where to find the cut lengths.
func description(_ summary: String, notes: [String] = [], cutLengths: String?) -> String {
    guard let cutLengths else {
        return ([summary] + notes + ["Switch on \"Show cut lengths\" for the cut lengths of the stock and the panels."]).joined(separator: "\n\n")
    }
    return [summary, cutLengths].joined(separator: "\n\n")
}

func eaveSupportSentence(_ support: EaveSupport) -> String {
    switch support {
    case .none: "Without support, the eave beam alone carries it."
    case .saddle: "The saddle sits over the box's top stock, so the roof lifts off."
    case .cornerShoe: "The corner shoe stands on a box's top corner connector, so the gable is flush with the box end and the roof lifts off."
    case .boxCorner: "The box's top corner is part of it, its hub directly under the eave hub, so the roof stays on the box. Print it on its +X side."
    }
}
