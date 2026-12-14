import Cadova

/// Panel slots requested for a connector. The layout decides which of them apply and how they
/// are sized and placed; see ``PanelSlot`` for the geometry.
public struct PanelSlots: Sendable, Hashable {
    /// Faces that should carry a slot. Faces across the stock axis, and all faces of a connector
    /// that isn't straight, are ignored.
    public var faces: [DirectionalAxis<D3>]
    /// Pairs of perpendicular arms that should hold a panel in the corner between them. Pairs
    /// without both arms, and pairs whose third axis has arms in both directions, are ignored.
    public var betweenArms: [ArmPair]
    /// Thickness of the panel, or `nil` for the rule's default: half the socket's outer size.
    /// It is capped at the stock size.
    public var panelThickness: Double?
    /// How far the walls stand out of the face (the slot depth), or `nil` for the rule's
    /// default: half the stock size.
    public var wallHeight: Double?
    /// Thickness of the panel on a face, overriding ``panelThickness`` for that face only, such as
    /// a thinner wall next to a thicker one. Also capped at the stock size. Faces without a slot
    /// are ignored.
    public var faceThicknesses: [DirectionalAxis<D3>: Double]
    /// Thickness of the panel between a pair of arms, overriding ``panelThickness`` for that panel
    /// only, such as a thick floor with thinner walls. Also capped at the stock size. Pairs
    /// without a panel are ignored.
    public var betweenArmsThicknesses: [ArmPair: Double]

    public init(
        faces: [DirectionalAxis<D3>] = [],
        betweenArms: [ArmPair] = [],
        panelThickness: Double? = nil,
        wallHeight: Double? = nil,
        faceThicknesses: [DirectionalAxis<D3>: Double] = [:],
        betweenArmsThicknesses: [ArmPair: Double] = [:]
    ) {
        self.faces = faces
        self.betweenArms = betweenArms
        self.panelThickness = panelThickness
        self.wallHeight = wallHeight
        self.faceThicknesses = faceThicknesses
        self.betweenArmsThicknesses = betweenArmsThicknesses
    }
}

/// Two perpendicular arm directions, without an order: the pair +X/+Y is the same as +Y/+X.
public struct ArmPair: Sendable, Hashable {
    public let first: DirectionalAxis<D3>
    public let second: DirectionalAxis<D3>

    public init(_ a: DirectionalAxis<D3>, _ b: DirectionalAxis<D3>) {
        precondition(a.axis != b.axis, "A panel between arms needs two perpendicular arms")
        // Keep one order, so equal pairs compare and hash equally
        let order: [DirectionalAxis<D3>] = [.maxX, .minX, .maxY, .minY, .maxZ, .minZ]
        let (i, j) = (order.firstIndex(of: a)!, order.firstIndex(of: b)!)
        (first, second) = i < j ? (a, b) : (b, a)
    }

    /// The axis the panel's plane is perpendicular to.
    public var normal: Axis3D { first.axis.third(with: second.axis) }
}
