import Cadova

/// Which of the two roof connectors to build.
public enum RoofConnectorKind: Sendable, Hashable {
    /// Two rafters meeting at the ridge, with the ridge beam along Y.
    case ridge
    /// One rafter rising towards −X from the eave, with the eave beam along Y.
    case eave
}

/// What an eave connector rests on. All supports put the eave connector's hub on the height of the
/// top of the box's corner connectors, so every eave connector of a roof sits at the same height.
public enum EaveSupport: Sendable, Hashable {
    /// Nothing below the hub, for an eave connector carried by the eave beam alone.
    case none
    /// A channel over the box's top stock, between the corners.
    case saddle(SaddleOptions)
    /// Walls around the two outer faces of a box's top corner connector, so a gable sits flush with
    /// the box's end.
    case cornerShoe(CornerShoeOptions)
    /// A box's top corner joined to the eave connector in one part, its hub directly under the
    /// eave hub, for a roof that stays on the box.
    case boxCorner(BoxCornerOptions)
}

/// The box's top corner joined under a gable eave connector. The box part always has the post
/// (−Z); its stock along the gable end (−X, under the rafter) and along the eave (on Y, away from
/// the gable) are optional.
public struct BoxCornerOptions: Sendable, Hashable {
    /// The box end the gable is at, in the eave connector's own frame: `.minY` or `.maxY`.
    public var gableSide: DirectionalAxis<D3>
    /// Whether the box part has an arm towards −X for the box's top stock along the gable end.
    public var hasGableEndStock: Bool
    /// Whether the box part has an arm along the eave, away from the gable side, for the box's top
    /// stock under the eave beam.
    public var hasEaveStock: Bool
    /// Gussets between the box part's arms, as on a box connector.
    public var gussets: GussetStyle
    /// Panels between the box part's arms, with directions in the box part's frame. Side-face
    /// slots are ignored. Without the stock along the eave, the pair of the eave direction and −Z
    /// is the box's side wall reaching up to the eave beam.
    public var panelSlots: PanelSlots

    public init(
        gableSide: DirectionalAxis<D3>,
        hasGableEndStock: Bool = true,
        hasEaveStock: Bool = true,
        gussets: GussetStyle = .none,
        panelSlots: PanelSlots = PanelSlots()
    ) {
        precondition(gableSide.axis == .y, "The gable is at a box end along Y")
        self.gableSide = gableSide
        self.hasGableEndStock = hasGableEndStock
        self.hasEaveStock = hasEaveStock
        self.gussets = gussets
        self.panelSlots = panelSlots
    }

    /// The direction along the eave, away from the gable: where the stock along the eave goes.
    public var eaveDirection: DirectionalAxis<D3> { gableSide.opposite }

    /// The box part's arm directions: the post, then the stock along the gable end and along the
    /// eave if they are on.
    public var armDirections: [DirectionalAxis<D3>] {
        [.minZ] + (hasGableEndStock ? [.minX] : []) + (hasEaveStock ? [eaveDirection] : [])
    }
}

/// Corner shoe of an eave connector that stands on a box's top corner connector.
public struct CornerShoeOptions: Sendable, Hashable {
    /// The box end the gable is at, in the eave connector's own frame: `.minY` or `.maxY`. The
    /// shoe's second wall goes on that side; the first one is always on +X, the outside of the box.
    public var gableSide: DirectionalAxis<D3>
    /// How far the shoe's walls reach down, or `nil` for the rule's default: half the stock size.
    public var depth: Double?

    public init(gableSide: DirectionalAxis<D3>, depth: Double? = nil) {
        precondition(gableSide.axis == .y, "The gable is at a box end along Y")
        self.gableSide = gableSide
        self.depth = depth
    }
}

/// Panels a roof connector holds: roof panels between the rafters and a gable panel under them.
public struct RoofPanels: Sendable, Hashable {
    /// Whether each rafter carries a roof panel slot on the faces towards a beam arm.
    public var roofPanels: Bool
    /// The side of the gable panel, `.minY` or `.maxY`, or `nil` for none. An eave connector on a
    /// corner shoe uses the shoe's gable side instead.
    public var gableSide: DirectionalAxis<D3>?
    /// Panel thickness, or `nil` for the rule's default: half the socket's outer size.
    public var panelThickness: Double?
    /// Slot depth, or `nil` for the rule's default: half the stock size.
    public var slotDepth: Double?
    /// Thickness of the roof panels, overriding ``panelThickness`` for them only, or `nil`.
    /// Also capped at the stock size.
    public var roofPanelThickness: Double?
    /// Thickness of the gable panel, overriding ``panelThickness`` for it only, or `nil`, such as
    /// a gable wall thinner than the roof skin. Also capped at the stock size.
    public var gablePanelThickness: Double?

    public init(
        roofPanels: Bool = false,
        gableSide: DirectionalAxis<D3>? = nil,
        panelThickness: Double? = nil,
        slotDepth: Double? = nil,
        roofPanelThickness: Double? = nil,
        gablePanelThickness: Double? = nil
    ) {
        precondition(gableSide == nil || gableSide?.axis == .y, "The gable is at a box end along Y")
        self.roofPanels = roofPanels
        self.gableSide = gableSide
        self.panelThickness = panelThickness
        self.slotDepth = slotDepth
        self.roofPanelThickness = roofPanelThickness
        self.gablePanelThickness = gablePanelThickness
    }

    /// Whether any panel is held.
    public var holdsPanels: Bool { roofPanels || gableSide != nil }
}

/// Saddle under an eave connector, which sits over the box's top stock.
public struct SaddleOptions: Sendable, Hashable {
    /// How far the saddle reaches down over the box's stock, or `nil` for the rule's default:
    /// half the stock size.
    public var depth: Double?
    /// Whether a screw through the outer saddle wall fixes the roof to the box.
    public var hasScrew: Bool

    public init(depth: Double? = nil, hasScrew: Bool = false) {
        self.depth = depth
        self.hasScrew = hasScrew
    }
}

/// What a roof connector for a gable roof should look like. Roof connectors use the box
/// connectors' coordinates: the hub at the origin, +Z up, the beams along Y and the rafters in the
/// XZ plane. The printed part depends only on the pitch, not on the roof width.
public struct RoofConnectorConfiguration: Sendable {
    /// Roof pitches a roof connector can be built for. Below 15° a roof sheds water poorly; above
    /// 60° the ridge's stop distance grows quickly and the part gets tall.
    public static let pitchRange: ClosedRange<Angle> = 15°...60°

    public var kind: RoofConnectorKind
    public var socket: SocketSpec
    public var socketDepth: Double
    /// Angle between a rafter and the horizontal.
    public var pitch: Angle
    /// Beam arms along Y: `.minY`, `.maxY` or both. A gable has one, an intermediate rafter both.
    public var beamArms: [DirectionalAxis<D3>]
    /// What an eave connector rests on; ignored on a ridge connector.
    public var support: EaveSupport
    /// Roof and gable panels held in slots on the rafters.
    public var panels: RoofPanels
    public var screw: SocketScrew?
    public var screwsPerArm: Int

    public init(
        kind: RoofConnectorKind,
        socket: SocketSpec,
        socketDepth: Double,
        pitch: Angle,
        beamArms: [DirectionalAxis<D3>] = [.minY, .maxY],
        support: EaveSupport = .none,
        panels: RoofPanels = RoofPanels(),
        screw: SocketScrew? = nil,
        screwsPerArm: Int = 1
    ) {
        precondition(socket.stock.isSquare, "Roof connectors support square stock only")
        precondition(Self.pitchRange.contains(pitch), "The roof pitch must be between 15° and 60°")
        precondition(beamArms.allSatisfy { $0.axis == .y }, "Beam arms run along Y")
        precondition(Set(beamArms).count == beamArms.count, "Each direction can have only one beam arm")
        precondition(screwsPerArm >= 0, "The number of screws can't be negative")
        self.kind = kind
        self.socket = socket
        self.socketDepth = socketDepth
        self.pitch = pitch
        self.beamArms = beamArms
        self.support = support
        self.panels = panels
        self.screw = screw
        self.screwsPerArm = screwsPerArm
    }
}
