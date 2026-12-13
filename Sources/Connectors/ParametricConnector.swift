import Cadova
import ConnectorKit
import Helical

/// Every customizer parameter of the connector model, read in one place so the model's
/// description and its geometry use the same configuration.
struct ConnectorParameters: Sendable {
    let configuration: ConnectorConfiguration
    let clearance: Double
    let showsStock: Bool
    let showsPanel: Bool

    /// Reads the parameters. Call this while a model is being built.
    static func read() -> ConnectorParameters {
        @Parameter("Stock size", in: 5...100, step: 0.5, unit: "mm", description: "Width of the square stock that goes into the sockets")
        var stockSize = 22.0

        @Parameter("Clearance", in: 0...1, step: 0.05, unit: "mm", description: "Total play between stock and socket, both sides combined. Also added to the screw holes.")
        var clearance = 0.2

        @Parameter("Socket depth", in: 5...100, step: 1, unit: "mm", description: "How far the stock goes into each socket")
        var socketDepth = 25.0

        @Parameter("Pass-through", description: "Axis along which the stock runs straight through the connector instead of stopping in the middle")
        var passThrough = PassThrough.none

        // Read in this order so the form keeps it
        let wallRule = Self.wallRule
        let arms = Self.arms
        let screw = Self.screwSize.screw
        let screwsPerArm = Self.screwsPerArm
        let gussets = Self.gussetStyle
        let panelSlots = Self.panelSlots(arms: arms)

        let configuration = ConnectorConfiguration(
            socket: SocketSpec(stock: Stock(size: stockSize), wallRule: wallRule),
            socketDepth: socketDepth,
            arms: arms,
            screw: screw,
            screwsPerArm: screwsPerArm,
            gussets: gussets,
            passThroughAxis: passThrough.axis,
            panelSlots: panelSlots
        )

        @Parameter("Show stock", description: "Show the inserted stock as reference. It isn't part of the printed model.")
        var showsStock = false

        let showsPanel = Self.showsPanel(with: panelSlots)

        return ConnectorParameters(
            configuration: configuration,
            clearance: clearance,
            showsStock: showsStock,
            showsPanel: showsPanel
        )
    }

    static var wallRule: WallRule {
        @Parameter("Wall sizing", description: "Size the sockets by their outer size, or by their wall thickness")
        var wallSizing = WallSizing.outerSize

        @Parameter("Minimum wall thickness", in: 0.4...5, step: 0.1, unit: "mm", description: "The wall is never thinner than this, even if the socket has to grow")
        var minimumThickness = WallRule.defaultMinimumThickness

        switch wallSizing {
        case .outerSize:
            @Parameter("Outer size", in: 6...120, step: 0.5, unit: "mm", description: "Outer width of each socket and of the hub")
            var outerSize = 27.0
            return WallRule(.outerSize(outerSize), minimumThickness: minimumThickness)

        case .wallThickness:
            @Parameter("Wall thickness", in: 0.4...10, step: 0.1, unit: "mm")
            var thickness = 2.4
            return WallRule(.thickness(thickness), minimumThickness: minimumThickness)
        }
    }

    static var arms: [Arm] {
        @Parameter("Arm towards +X") var positiveX = true
        @Parameter("Arm towards −X") var negativeX = false
        @Parameter("Arm towards +Y") var positiveY = true
        @Parameter("Arm towards −Y") var negativeY = false
        @Parameter("Arm towards +Z") var positiveZ = true
        @Parameter("Arm towards −Z") var negativeZ = false

        let choices: [(Bool, DirectionalAxis<D3>)] = [
            (positiveX, .maxX), (negativeX, .minX),
            (positiveY, .maxY), (negativeY, .minY),
            (positiveZ, .maxZ), (negativeZ, .minZ),
        ]
        return choices.filter(\.0).map { Arm($0.1) }
    }

    static var gussetStyle: GussetStyle {
        @Parameter("Gussets", description: "Brace each pair of perpendicular arms with a quarter-disc plate")
        var hasGussets = true

        guard hasGussets else { return .none }

        @Parameter("Gusset overhang", in: 0...50, step: 1, unit: "mm", description: "How far the gusset's arc bulges into the corner between the arms. Gussets always end at the socket ends.")
        var overhang = 8.0

        return .quarterDisc(overhang: overhang)
    }

    /// Panel slots are only offered on a straight connector with arms, and only on the four side
    /// faces along its axis, because the layout ignores them everywhere else.
    static func panelSlots(arms: [Arm]) -> PanelSlots {
        let armSet = ArmSet(arms)
        guard let axis = armSet.straightAxis else { return cornerPanels(arms: armSet) }

        var faces: [DirectionalAxis<D3>] = []
        if axis != .x {
            @Parameter("Panel slot on +X") var positiveX = false
            @Parameter("Panel slot on −X") var negativeX = false
            if positiveX { faces.append(.maxX) }
            if negativeX { faces.append(.minX) }
        }
        if axis != .y {
            @Parameter("Panel slot on +Y") var positiveY = false
            @Parameter("Panel slot on −Y") var negativeY = false
            if positiveY { faces.append(.maxY) }
            if negativeY { faces.append(.minY) }
        }
        if axis != .z {
            @Parameter("Panel slot on +Z") var positiveZ = false
            @Parameter("Panel slot on −Z") var negativeZ = false
            if positiveZ { faces.append(.maxZ) }
            if negativeZ { faces.append(.minZ) }
        }
        guard !faces.isEmpty else { return PanelSlots() }

        return PanelSlots(faces: faces, panelThickness: panelThickness, wallHeight: panelSlotDepth)
    }

    /// One switch per pair of perpendicular arms that can hold a panel between them.
    static func cornerPanels(arms: ArmSet) -> PanelSlots {
        var pairs: [ArmPair] = []
        for pair in arms.panelPairs {
            let label = "Panel between \(name(of: pair.first)) and \(name(of: pair.second))"
            @Parameter(label, description: "A panel in the corner between these arms, flush with the outer side, resting on the gusset if there is one. Measured over the connectors, cut the panel like the stock along its edges.")
            var holdsPanel = false
            if holdsPanel { pairs.append(pair) }
        }
        guard !pairs.isEmpty else { return PanelSlots() }
        return PanelSlots(betweenArms: pairs, panelThickness: panelThickness, wallHeight: panelSlotDepth)
    }

    static func name(of direction: DirectionalAxis<D3>) -> String {
        let axis = ["X", "Y", "Z"][direction.axis.index]
        return (direction.axisDirection == .positive ? "+" : "−") + axis
    }

    /// `nil` uses the rule's default: half the socket's outer size.
    static var panelThickness: Double? {
        @Parameter("Panel thickness", description: "Thickness of the panel that slides into the slots")
        var sizing = PanelThicknessSizing.halfSocket
        guard sizing == .custom else { return nil }

        @Parameter("Custom panel thickness", in: 0.5...100, step: 0.5, unit: "mm", description: "At most the stock size; a thicker value is capped, so the slot never gets wider than the socket face")
        var thickness = 13.5
        return thickness
    }

    /// `nil` uses the rule's default: half the stock size.
    static var panelSlotDepth: Double? {
        @Parameter("Slot depth", description: "How far the panel goes into the slot")
        var sizing = SlotDepthSizing.halfStock
        guard sizing == .custom else { return nil }

        @Parameter("Custom slot depth", in: 1...100, step: 0.5, unit: "mm")
        var depth = 11.0
        return depth
    }

    static func showsPanel(with panelSlots: PanelSlots) -> Bool {
        guard !panelSlots.faces.isEmpty || !panelSlots.betweenArms.isEmpty else { return false }
        @Parameter("Show panel", description: "Show the panel in each slot as reference. It isn't part of the printed model.")
        var showsPanel = false
        return showsPanel
    }

    static var screwSize: ScrewSize {
        @Parameter("Screws", description: "Countersunk screw that secures the stock in each socket")
        var screwSize = ScrewSize.m3
        return screwSize
    }

    static var screwsPerArm: Int {
        guard screwSize != .none else { return 0 }
        @Parameter("Screws per arm", in: 1...2, description: "A second screw goes on the opposite face, offset along the socket")
        var count = 1
        return count
    }
}

/// The connector built from the customizer parameters, with the inserted stock as reference.
struct ParametricConnector: Geometry3D {
    let parameters: ConnectorParameters

    var body: any Geometry3D {
        Connector(parameters.configuration)
            .adding {
                if parameters.showsStock {
                    InsertedStock(parameters.configuration, length: 2 * parameters.configuration.socketDepth)
                        .inBackground()
                }
                if parameters.showsPanel {
                    InsertedPanel(
                        parameters.configuration,
                        length: 2 * parameters.configuration.socketDepth,
                        height: 2 * parameters.configuration.socketDepth
                    )
                    .inBackground()
                }
            }
            .withTolerance(parameters.clearance)
    }
}

enum PassThrough: String, ParameterChoice {
    case none
    case x = "X"
    case y = "Y"
    case z = "Z"

    var displayName: String {
        self == .none ? "None" : rawValue
    }

    var axis: Axis3D? {
        switch self {
        case .none: nil
        case .x: .x
        case .y: .y
        case .z: .z
        }
    }
}

enum WallSizing: String, ParameterChoice {
    case outerSize
    case wallThickness
}

enum ScrewSize: String, ParameterChoice {
    case none
    case m2 = "M2"
    case m2p5 = "M2.5"
    case m3 = "M3"
    case m4 = "M4"
    case m5 = "M5"
    case m6 = "M6"

    var displayName: String {
        self == .none ? "No screws" : rawValue
    }

    var screw: SocketScrew? {
        switch self {
        case .none: nil
        case .m2: .countersunk(.m2)
        case .m2p5: .countersunk(.m2p5)
        case .m3: .countersunk(.m3)
        case .m4: .countersunk(.m4)
        case .m5: .countersunk(.m5)
        case .m6: .countersunk(.m6)
        }
    }
}

enum PanelThicknessSizing: String, ParameterChoice {
    case halfSocket
    case custom

    var displayName: String {
        switch self {
        case .halfSocket: "Half the socket size"
        case .custom: "Custom"
        }
    }
}

enum SlotDepthSizing: String, ParameterChoice {
    case halfStock
    case custom

    var displayName: String {
        switch self {
        case .halfStock: "Half the stock size"
        case .custom: "Custom"
        }
    }
}
