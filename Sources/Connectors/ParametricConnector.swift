import Cadova
import ConnectorKit
import Helical

/// Every customizer parameter of the connector model, read in one place so the model's
/// description and its geometry use the same configuration.
struct ConnectorParameters: Sendable {
    /// What the model builds: a box connector or one of the roof connectors.
    enum Shape: Sendable {
        case box(ConnectorConfiguration)
        /// `box` is only read while the cut lengths are shown, because only they need it.
        case roof(RoofConnectorConfiguration, box: RoofReportBox?)
    }

    /// The box under the roof, only used for the roof's cut lengths.
    struct RoofReportBox: Sendable {
        let width: Double
        /// Only read for a gable wall that continues as the box end wall.
        let height: Double?
    }

    let shape: Shape
    let clearance: Double
    let showsStock: Bool
    let showsPanel: Bool
    /// Whether the description reports the cut lengths, which can run to several paragraphs and
    /// would push the parameters out of view.
    let showsCutLengths: Bool

    /// Reads the parameters. Call this while a model is being built.
    static func read() -> ConnectorParameters {
        @Parameter("Connector type", description: "A connector for boxes and frames, or a ridge or eave connector for a gable roof")
        var type = ConnectorType.box

        @Parameter("Stock size", in: 5...100, step: 0.5, unit: "mm", description: "Width of the square stock that goes into the sockets")
        var stockSize = 22.0

        @Parameter("Clearance", in: 0...1, step: 0.05, unit: "mm", description: "Total play between stock and socket, both sides combined. Also added to the screw holes.")
        var clearance = 0.2

        @Parameter("Socket depth", in: 5...100, step: 1, unit: "mm", description: "How far the stock goes into each socket")
        var socketDepth = 25.0

        let socket = { (wallRule: WallRule) in SocketSpec(stock: Stock(size: stockSize), wallRule: wallRule) }

        guard type == .box else {
            let kind: RoofConnectorKind = type == .ridge ? .ridge : .eave
            let roof = Self.roofConfiguration(kind: kind, socket: socket(Self.wallRule), socketDepth: socketDepth)

            @Parameter("Show stock", description: "Show the inserted stock as reference. It isn't part of the printed model.")
            var showsStock = false

            var showsPanel = false
            var boxPanels = false
            if case .boxCorner(let box) = roof.support {
                boxPanels = !box.panelSlots.betweenArms.isEmpty
            }
            if roof.panels.holdsPanels || boxPanels {
                @Parameter("Show panel", description: "Show the panels in the slots as reference. They aren't part of the printed model.")
                var shows = false
                showsPanel = shows
            }

            let showsCutLengths = Self.showsCutLengths
            return ConnectorParameters(
                shape: .roof(roof, box: showsCutLengths ? Self.roofReportBox(for: roof) : nil),
                clearance: clearance,
                showsStock: showsStock,
                showsPanel: showsPanel,
                showsCutLengths: showsCutLengths
            )
        }

        @Parameter("Pass-through", description: "Axis along which the stock runs straight through the connector instead of stopping in the middle")
        var passThrough = PassThrough.none

        // Read in this order so the form keeps it
        let wallRule = Self.wallRule
        let arms = Self.arms
        let screw = Self.screwSize.screw
        let screwsPerArm = Self.screwsPerArm
        let screwedArms = Self.armScrews(arms, hasScrews: screw != nil)
        let gussets = Self.gussetStyle
        let panelSlots = Self.panelSlots(arms: arms)

        var configuration = ConnectorConfiguration(
            socket: socket(wallRule),
            socketDepth: socketDepth,
            arms: screwedArms,
            screw: screw,
            screwsPerArm: screwsPerArm,
            gussets: gussets,
            passThroughAxis: passThrough.axis,
            panelSlots: panelSlots
        )
        configuration.shoe = Self.shoe(for: configuration)

        @Parameter("Show stock", description: "Show the inserted stock as reference. It isn't part of the printed model.")
        var showsStock = false

        let showsPanel = Self.showsPanel(with: panelSlots)

        return ConnectorParameters(
            shape: .box(configuration),
            clearance: clearance,
            showsStock: showsStock,
            showsPanel: showsPanel,
            showsCutLengths: Self.showsCutLengths
        )
    }

    /// Off by default, so the description stays short and the parameters stay in view.
    static var showsCutLengths: Bool {
        @Parameter("Show cut lengths", description: "Add the cut lengths of the stock and the panels to the description")
        var shows = false
        return shows
    }

    /// The box under the roof, for the roof's cut lengths: its width, and its height for a gable
    /// wall that continues as the box end wall.
    static func roofReportBox(for configuration: RoofConnectorConfiguration) -> RoofReportBox {
        @Parameter("Box width", in: 50...5000, step: 1, unit: "mm", description: "Width of the box under the roof, over its outside. Only used for the cut lengths in the description.")
        var boxWidth = 600.0

        var boxHeight: Double?
        if RoofLayout(configuration: configuration, clearance: 0).continuesGableWall {
            @Parameter("Box height", in: 50...5000, step: 1, unit: "mm", description: "Height of the box over its connectors, from the bottom of the lower corners to the top of the box corner. Only used for the size of the gable wall that continues as the box end wall.")
            var height = 500.0
            boxHeight = height
        }
        return RoofReportBox(width: boxWidth, height: boxHeight)
    }

    /// Roof connector parameters: pitch, beam arms, screws and, for an eave connector, its support.
    static func roofConfiguration(kind: RoofConnectorKind, socket: SocketSpec, socketDepth: Double) -> RoofConnectorConfiguration {
        @Parameter("Roof pitch", in: 15...60, step: 1, unit: "°", description: "Angle between the rafters and the horizontal. The printed parts depend only on the pitch, not on the roof width.")
        var pitch = 30.0

        var beamArms: [DirectionalAxis<D3>] = []
        switch kind {
        case .ridge:
            @Parameter("Ridge beam towards −Y", description: "Switch off one side at a gable") var negative = true
            @Parameter("Ridge beam towards +Y", description: "Switch off one side at a gable") var positive = true
            if negative { beamArms.append(.minY) }
            if positive { beamArms.append(.maxY) }
        case .eave:
            @Parameter("Eave beam towards −Y", description: "The eave beam carries a gable past the end of the box") var negative = true
            @Parameter("Eave beam towards +Y", description: "The eave beam carries a gable past the end of the box") var positive = true
            if negative { beamArms.append(.minY) }
            if positive { beamArms.append(.maxY) }
        }

        let screw = screwSize.screw
        let screwsPerArm = Self.screwsPerArm
        let support = kind == .eave ? eaveSupport(hasScrews: screw != nil) : EaveSupport.none

        let panels = roofPanels(support: support)

        return RoofConnectorConfiguration(
            kind: kind,
            socket: socket,
            socketDepth: socketDepth,
            pitch: Angle(degrees: pitch),
            beamArms: beamArms,
            support: support,
            panels: panels,
            screw: screw,
            screwsPerArm: screwsPerArm
        )
    }

    /// Roof panels between the rafters and the gable panel under them. An eave connector on a
    /// corner shoe or a box corner takes its gable side, so it only asks whether there is a gable
    /// panel.
    static func roofPanels(support: EaveSupport) -> RoofPanels {
        @Parameter("Roof panels", description: "Slots on the rafter faces towards a beam arm hold the roof panels between the rafters, flush with the outer side")
        var roofPanels = false
        let roofPanelThickness = roofPanels ? thicknessOverride("Roof panel thickness", custom: "Custom roof panel thickness") : nil

        var gableSide: DirectionalAxis<D3>?
        if case .cornerShoe(let shoe) = support {
            @Parameter("Gable panel", description: "A slot under the rafter holds the gable wall on the corner shoe's gable side")
            var holdsGable = false
            if holdsGable { gableSide = shoe.gableSide }
        } else if case .boxCorner(let box) = support {
            @Parameter("Gable panel", description: "A slot under the rafter holds the gable wall on the box corner's gable side. Without the box stock along the gable end, the gable wall continues down as the box end wall, in a slot on the post.")
            var holdsGable = false
            if holdsGable { gableSide = box.gableSide }
        } else {
            @Parameter("Gable panel", description: "A slot under each rafter holds the gable wall, flush with this side")
            var side = GablePanelSide.none
            gableSide = side.direction
        }
        guard roofPanels || gableSide != nil else { return RoofPanels() }
        let gablePanelThickness = gableSide != nil ? thicknessOverride("Gable panel thickness", custom: "Custom gable panel thickness") : nil
        return RoofPanels(
            roofPanels: roofPanels,
            gableSide: gableSide,
            panelThickness: panelThickness,
            slotDepth: panelSlotDepth,
            roofPanelThickness: roofPanelThickness,
            gablePanelThickness: gablePanelThickness
        )
    }

    static func eaveSupport(hasScrews: Bool) -> EaveSupport {
        @Parameter("Eave support", description: "Saddle: sits over the box's top stock between the corners. Corner shoe: stands on a box's top corner connector, so the gable is flush with the box end. Box corner: the box's top corner and the eave connector in one part, for a roof that stays on. None: carried by the eave beam alone.")
        var choice = EaveSupportChoice.saddle

        switch choice {
        case .none:
            return .none

        case .saddle:
            @Parameter("Saddle depth", description: "How far the saddle reaches down over the box's stock")
            var sizing = SlotDepthSizing.halfStock
            var depth: Double?
            if sizing == .custom {
                @Parameter("Custom saddle depth", in: 1...100, step: 0.5, unit: "mm")
                var custom = 11.0
                depth = custom
            }

            var hasScrew = false
            if hasScrews {
                @Parameter("Saddle screw", description: "A screw through the outer saddle wall fixes the roof to the box")
                var screwed = false
                hasScrew = screwed
            }
            return .saddle(SaddleOptions(depth: depth, hasScrew: hasScrew))

        case .cornerShoe:
            let side = gableSide

            @Parameter("Shoe depth", description: "How far the shoe's walls reach down over the corner connector")
            var sizing = SlotDepthSizing.halfStock
            var depth: Double?
            if sizing == .custom {
                @Parameter("Custom shoe depth", in: 1...100, step: 0.5, unit: "mm")
                var custom = 11.0
                depth = custom
            }
            return .cornerShoe(CornerShoeOptions(gableSide: side, depth: depth))

        case .boxCorner:
            return .boxCorner(boxCorner(gableSide: gableSide))
        }
    }

    /// The box end the gable is at, shared by the corner shoe and the box corner.
    static var gableSide: DirectionalAxis<D3> {
        @Parameter("Gable side", description: "The box end the gable is at, with the rafter rising towards −X as shown. For the eave on the other side, build the opposite side and turn the part around.")
        var side = GableSide.negativeY
        return side == .negativeY ? .minY : .maxY
    }

    /// The box's top corner under the eave hub: which of its stock it takes, and its gussets and
    /// panels between arms, like a box connector's.
    static func boxCorner(gableSide: DirectionalAxis<D3>) -> BoxCornerOptions {
        @Parameter("Box stock along the gable end", description: "An arm towards −X, under the rafter, for the box's top stock along the gable end. Without it, a gable wall continues down as the box end wall.")
        var gableEndStock = true
        @Parameter("Box stock along the eave", description: "An arm along the eave, under the eave beam, for the box's top stock along the side")
        var eaveStock = true

        var options = BoxCornerOptions(gableSide: gableSide, hasGableEndStock: gableEndStock, hasEaveStock: eaveStock)
        // Gussets and panels between arms only lie between the post and a horizontal arm
        if gableEndStock || eaveStock {
            options.gussets = gussetStyle
            options.panelSlots = cornerPanels(arms: ArmSet(options.armDirections.map { Arm($0) }))
        }
        if !eaveStock {
            // Without the stock along the eave, the side wall reaches up to the eave beam
            let pair = ArmPair(options.eaveDirection, .minZ)
            let between = "between \(name(of: pair.first)) and \(name(of: pair.second))"
            @Parameter("Side wall \(between)", description: "The box's side wall up to the eave beam, flush with the outside: slots under the eave beam and on the post hold it. Cut it one hub taller than a wall under the box's top stock.")
            var holdsWall = false
            if holdsWall {
                options.panelSlots.betweenArms.append(pair)
                options.panelSlots.betweenArmsThicknesses[pair] = thicknessOverride("Thickness of side wall", custom: "Custom thickness of side wall")
                options.panelSlots.panelThickness = panelThickness
                options.panelSlots.wallHeight = panelSlotDepth
            }
        }
        return options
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

    /// Shoe walls are only offered on the side faces that can take one, as the layout's rule
    /// decides: none with an arm or a panel slot towards −Z, or on a face with an arm or a slot.
    static func shoe(for configuration: ConnectorConfiguration) -> ShoeOptions? {
        var probe = configuration
        probe.shoe = ShoeOptions(walls: [.maxX, .minX, .maxY, .minY])
        let possible = ConnectorLayout(configuration: probe, clearance: 0).shoeWalls

        var walls: Set<DirectionalAxis<D3>> = []
        for face in [DirectionalAxis<D3>.maxX, .minX, .maxY, .minY] where possible.contains(face) {
            @Parameter("Shoe wall on \(name(of: face))", description: "A wall hanging down on this side, so the connector stands on the connector below, such as the top corner of a box under a stacked box, and lifts off")
            var hasWall = false
            if hasWall { walls.insert(face) }
        }
        guard !walls.isEmpty else { return nil }

        @Parameter("Shoe depth", description: "How far the shoe's walls reach down over the connector below")
        var sizing = SlotDepthSizing.halfStock
        var depth: Double?
        if sizing == .custom {
            @Parameter("Custom shoe depth", in: 1...100, step: 0.5, unit: "mm")
            var custom = 11.0
            depth = custom
        }
        return ShoeOptions(walls: walls, depth: depth)
    }

    /// Panel slots are only offered on a straight connector with arms, and only on the four side
    /// faces along its axis, because the layout ignores them everywhere else.
    static func panelSlots(arms: [Arm]) -> PanelSlots {
        let armSet = ArmSet(arms)
        guard let axis = armSet.straightAxis else { return cornerPanels(arms: armSet) }

        var faces: [DirectionalAxis<D3>] = []
        var thicknesses: [DirectionalAxis<D3>: Double] = [:]
        let sideFaces: [DirectionalAxis<D3>] = [.maxX, .minX, .maxY, .minY, .maxZ, .minZ].filter { $0.axis != axis }
        for face in sideFaces {
            @Parameter("Panel slot on \(name(of: face))") var holdsPanel = false
            guard holdsPanel else { continue }
            faces.append(face)
            // Its own thickness right after its switch, so it is only offered for a slot that exists
            thicknesses[face] = thicknessOverride(
                "Thickness of panel on \(name(of: face))",
                custom: "Custom thickness of panel on \(name(of: face))"
            )
        }
        guard !faces.isEmpty else { return PanelSlots() }

        return PanelSlots(faces: faces, panelThickness: panelThickness, wallHeight: panelSlotDepth, faceThicknesses: thicknesses)
    }

    /// One switch per pair of perpendicular arms that can hold a panel between them.
    static func cornerPanels(arms: ArmSet) -> PanelSlots {
        var pairs: [ArmPair] = []
        var thicknesses: [ArmPair: Double] = [:]
        for pair in arms.panelPairs {
            let between = "between \(name(of: pair.first)) and \(name(of: pair.second))"
            @Parameter("Panel \(between)", description: "A panel in the corner between these arms, flush with the outer side, resting on the gusset if there is one. Measured over the connectors, cut the panel like the stock along its edges.")
            var holdsPanel = false
            guard holdsPanel else { continue }
            pairs.append(pair)
            thicknesses[pair] = thicknessOverride("Thickness of panel \(between)", custom: "Custom thickness of panel \(between)")
        }
        guard !pairs.isEmpty else { return PanelSlots() }
        return PanelSlots(betweenArms: pairs, panelThickness: panelThickness, wallHeight: panelSlotDepth, betweenArmsThicknesses: thicknesses)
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

    /// The thickness of one panel: `nil` for the shared panel thickness, or its own value.
    static func thicknessOverride(_ label: String, custom customLabel: String) -> Double? {
        @Parameter(label, description: "This panel's thickness, if it differs from the others, such as a thicker floor with thinner walls")
        var choice = PanelThicknessOverride.sameAsPanels
        guard choice == .custom else { return nil }

        @Parameter(customLabel, in: 0.5...100, step: 0.5, unit: "mm", description: "At most the stock size; a thicker value is capped, so the slot never gets wider than the socket face")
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

    /// One switch per arm while there are screws: an arm switched off gets no screw holes, for
    /// stock that is glued in.
    static func armScrews(_ arms: [Arm], hasScrews: Bool) -> [Arm] {
        guard hasScrews else { return arms }
        var result: [Arm] = []
        for arm in arms {
            @Parameter("Screws in \(name(of: arm.direction)) arm", description: "Switch off for an arm whose stock is glued in: it gets no screw holes")
            var screwed = true
            result.append(screwed ? arm : Arm(arm.direction, screws: []))
        }
        return result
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
        switch parameters.shape {
        case .box(let configuration):
            box(configuration)
        case .roof(let configuration, _):
            RoofConnector(configuration)
                .adding {
                    if parameters.showsStock {
                        InsertedRoofStock(configuration, length: 2 * configuration.socketDepth)
                            .inBackground()
                    }
                    if parameters.showsPanel {
                        InsertedRoofPanels(
                            configuration,
                            length: 2 * configuration.socketDepth,
                            width: 2 * configuration.socketDepth,
                            height: 2 * configuration.socketDepth
                        )
                        .inBackground()
                    }
                }
                .withTolerance(parameters.clearance)
        }
    }

    @GeometryBuilder3D
    func box(_ configuration: ConnectorConfiguration) -> any Geometry3D {
        Connector(configuration)
            .adding {
                if parameters.showsStock {
                    InsertedStock(configuration, length: 2 * configuration.socketDepth)
                        .inBackground()
                }
                if parameters.showsPanel {
                    InsertedPanel(
                        configuration,
                        length: 2 * configuration.socketDepth,
                        height: 2 * configuration.socketDepth
                    )
                    .inBackground()
                }
            }
            .withTolerance(parameters.clearance)
    }
}

enum ConnectorType: String, ParameterChoice {
    case box
    case ridge
    case eave

    var displayName: String {
        switch self {
        case .box: "Box connector"
        case .ridge: "Ridge connector"
        case .eave: "Eave connector"
        }
    }
}

enum EaveSupportChoice: String, ParameterChoice {
    case saddle
    case cornerShoe
    case boxCorner
    case none

    var displayName: String {
        switch self {
        case .saddle: "Saddle"
        case .cornerShoe: "Corner shoe"
        case .boxCorner: "Box corner"
        case .none: "None"
        }
    }
}

enum GablePanelSide: String, ParameterChoice {
    case none
    case negativeY
    case positiveY

    var displayName: String {
        switch self {
        case .none: "None"
        case .negativeY: "−Y side"
        case .positiveY: "+Y side"
        }
    }

    var direction: DirectionalAxis<D3>? {
        switch self {
        case .none: nil
        case .negativeY: .minY
        case .positiveY: .maxY
        }
    }
}

enum GableSide: String, ParameterChoice {
    case negativeY
    case positiveY

    var displayName: String {
        self == .negativeY ? "−Y" : "+Y"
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

enum PanelThicknessOverride: String, ParameterChoice {
    case sameAsPanels
    case custom

    var displayName: String {
        switch self {
        case .sameAsPanels: "Same as panels"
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
