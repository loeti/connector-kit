import Cadova

/// Everything that describes a connector.
public struct ConnectorConfiguration: Sendable {
    public var socket: SocketSpec
    /// Insertion depth of each socket, measured from the hub face.
    public var socketDepth: Double
    public var arms: [Arm]
    public var screw: SocketScrew?
    /// Number of screws per arm when the layout places them.
    public var screwsPerArm: Int
    public var gussets: GussetStyle
    /// Axis along which the stock runs straight through the hub instead of stopping at it.
    public var passThroughAxis: Axis3D?
    /// Stop inside a straight connector, used when all arms lie on one axis and the stock
    /// doesn't pass through.
    public var stopLip: StopLip
    /// Panel slots on the outside of a straight connector.
    public var panelSlots: PanelSlots
    /// Shoe walls under the connector, so it stands on the connector below, or `nil` for none.
    public var shoe: ShoeOptions?
    /// Whether the connector keeps a full hub even if all its arms lie on one axis, such as the box
    /// corner under an eave connector with only its post. Such a connector has no stop lip and no
    /// side-face panel slots.
    package var keepsHub = false
    /// Sides fixed as the outside, such as the box corner under an eave connector, whose outside
    /// follows from the gable side rather than from its arms. Along an axis with a fixed side,
    /// gussets and panels between arms sit flush with it, and no screws go on these sides.
    package var fixedOuterSides: Set<DirectionalAxis<D3>> = []

    public init(
        socket: SocketSpec,
        socketDepth: Double,
        arms: [Arm],
        screw: SocketScrew? = nil,
        screwsPerArm: Int = 1,
        gussets: GussetStyle = .none,
        passThroughAxis: Axis3D? = nil,
        stopLip: StopLip = StopLip(thickness: 1, protrusion: 0.5),
        panelSlots: PanelSlots = PanelSlots(),
        shoe: ShoeOptions? = nil
    ) {
        precondition(socket.stock.isSquare, "Connectors currently support square stock only")
        precondition(Set(arms.map(\.direction)).count == arms.count, "Each direction can have only one arm")
        precondition(screwsPerArm >= 0, "The number of screws can't be negative")
        self.socket = socket
        self.socketDepth = socketDepth
        self.arms = arms
        self.screw = screw
        self.screwsPerArm = screwsPerArm
        self.gussets = gussets
        self.passThroughAxis = passThroughAxis
        self.stopLip = stopLip
        self.panelSlots = panelSlots
        self.shoe = shoe
    }
}

/// Shoe of a box connector that stands on the connector below, such as the top corner of a box
/// under a stacked box.
public struct ShoeOptions: Sendable, Hashable {
    /// Side faces (±X, ±Y) that should get a wall. Faces with an arm or a panel slot, and every face
    /// of a connector without arms or with an arm or slot towards −Z, are ignored.
    public var walls: Set<DirectionalAxis<D3>>
    /// How far the walls reach down, or `nil` for the rule's default: half the stock size.
    public var depth: Double?

    public init(walls: Set<DirectionalAxis<D3>>, depth: Double? = nil) {
        precondition(depth.map { $0 > 0 } ?? true, "A shoe needs some depth")
        self.walls = walls
        self.depth = depth
    }
}
