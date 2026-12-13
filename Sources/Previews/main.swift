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
    }
}
