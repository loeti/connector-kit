import Cadova
import ConnectorKit

// Previews of single components, comparable to #Preview in SwiftUI.
//
// Each component declares its `preview` next to its code. To look at one, open its file in
// Cadova Viewer (Models/Previews/<name>.3mf) and run this target with `--model "Previews/<name>"`;
// the viewer updates on every run.

await Project {
    await Group("Previews") {
        await Model("Socket") { Socket.preview }
        await Model("Hub") { Hub.preview }
        await Model("Gusset") { Gusset.preview }
        await Model("Screw hole") { ScrewHole.preview }
        await Model("Panel slot") { PanelSlot.preview }
        await Model("Connector with panel slots") { Connector.preview }
        await Model("Box corners stacked") { Connector.stackingPreview }
        await Model("Edge connector with a shoe") { Connector.edgeShoePreview }
        await Model("Saddle") { Saddle.preview }
        await Model("Ridge connector") { RoofConnector.ridgePreview }
        await Model("Eave connector") { RoofConnector.eavePreview }
        await Model("Corner shoe") { CornerShoe.preview }
        await Model("Eave connector on a corner") { RoofConnector.cornerShoePreview }
        await Model("Ridge connector with panels") { RoofConnector.panelPreview(.ridge) }
        await Model("Eave connector with panels") { RoofConnector.panelPreview(.eave) }
        await Model("Eave connector on a box corner") { RoofConnector.boxCornerPreview(gableEndStock: true) }
        await Model("Eave connector on a box post") { RoofConnector.boxCornerPreview(gableEndStock: false) }
        await Model("Eave connector with a side wall") { RoofConnector.boxCornerPreview(gableEndStock: true, eaveStock: false) }
        await Model("Box with roof") { BoxWithRoof.preview }
        await Model("Gallery") { Gallery.preview }
    }
}
