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
                description: """
                    Joins square stock with sockets along any of the six axis directions. Each socket wall follows the sizing rule, never going below the minimum thickness.\(layout.shoe == nil ? "" : " The shoe stands on the connector below, such as the top corner of a box under a stacked box, so the box above lifts off. It adds no height.")

                    \(CutLengthReport(layout: layout).text)
                    """
            )
        case .roof(let configuration, let boxWidth, let boxHeight):
            let layout = RoofLayout(configuration: configuration, clearance: parameters.clearance)
            Metadata(
                title: "Connector",
                description: """
                    \(configuration.kind == .ridge ? "Joins two rafters of a gable roof at the ridge, with the ridge beam along Y." : "Joins a rafter of a gable roof to the eave beam along Y. Turned 180° about Z, the same part fits the other eave. " + eaveSupportSentence(configuration.support))

                    \(RoofCutLengthReport(layout: layout, boxWidth: boxWidth, boxHeight: boxHeight).text)
                    """
            )
        }
        ParametricConnector(parameters: parameters)
    }
}

func eaveSupportSentence(_ support: EaveSupport) -> String {
    switch support {
    case .none: "Without support, the eave beam alone carries it."
    case .saddle: "The saddle sits over the box's top stock, so the roof lifts off."
    case .cornerShoe: "The corner shoe stands on a box's top corner connector, so the gable is flush with the box end and the roof lifts off."
    case .boxCorner: "The box's top corner is part of it, its hub directly under the eave hub, so the roof stays on the box. Print it on its +X side."
    }
}
