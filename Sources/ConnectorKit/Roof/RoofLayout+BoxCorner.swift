import Cadova

/// The box's top corner joined under a gable eave connector. See the `eave-box-corners` spec.
///
/// The box part is a regular box connector, built by ``ConnectorLayout`` from
/// ``boxCornerConfiguration`` and moved down by one hub, so its hub lies directly under the eave
/// hub, where a +Z arm would be.
public extension RoofLayout {
    var boxCornerOptions: BoxCornerOptions? {
        guard configuration.kind == .eave, case .boxCorner(let options) = configuration.support else { return nil }
        return options
    }

    /// Rule: the box part's hub lies directly under the eave hub, so the eave hub stands at the
    /// height of the top of the box's corners, like on a corner shoe.
    var boxCornerOffset: Vector3D { Vector3D(0, 0, -hubSize) }

    /// The box part as a box connector in its own frame, hub at the origin: the post, and the stock
    /// along the gable end and along the eave if they are on. Rule: it keeps a full hub even with
    /// the post alone, because the eave hub stands on it. Its outer sides are fixed: +X, the gable
    /// side and the top (+Z), where the eave part sits, whichever arms it has, so gussets and panels
    /// sit on the box's outside and screws stay off it.
    var boxCornerConfiguration: ConnectorConfiguration? {
        guard let options = boxCornerOptions else { return nil }
        var box = ConnectorConfiguration(
            socket: configuration.socket,
            socketDepth: configuration.socketDepth,
            arms: options.armDirections.map { Arm($0) },
            screw: configuration.screw,
            screwsPerArm: configuration.screwsPerArm,
            gussets: options.gussets,
            panelSlots: PanelSlots(
                betweenArms: options.panelSlots.betweenArms,
                panelThickness: options.panelSlots.panelThickness,
                wallHeight: options.panelSlots.wallHeight,
                betweenArmsThicknesses: options.panelSlots.betweenArmsThicknesses
            )
        )
        box.keepsHub = true
        box.fixedOuterSides = [.maxX, options.gableSide, .maxZ]

        // A screw on the post's face with the side wall's slot goes in the slot or beside it, like
        // on any slotted face
        if let pair = eaveWallPair, let sizing = eaveWallSizing {
            let layout = ConnectorLayout(configuration: box, clearance: clearance)
            let offset = PanelSizing.screwOffset(
                faceWidth: dimensions.outerWidth,
                slotWidth: sizing.slotWidth,
                wallThickness: sizing.wallThickness,
                flushSign: DirectionalAxis<D3>.maxX.sign
            )
            box.arms = box.arms.map { arm in
                guard arm.direction == .minZ else { return arm }
                let placements = layout.screwPlacements(on: layout.screwSides(for: arm)).map { placement in
                    var placed = placement
                    if placed.side == pair.first { placed.offset = offset }
                    return placed
                }
                return Arm(arm.direction, screws: placements)
            }
        }
        return box
    }

    /// The box part's layout, in its own frame.
    var boxCornerLayout: ConnectorLayout? {
        boxCornerConfiguration.map { ConnectorLayout(configuration: $0, clearance: clearance) }
    }

    /// The box part in place under the eave hub, with its cavities already cut.
    var boxCorner: (any Geometry3D)? {
        boxCornerConfiguration.map { Connector($0).translated(boxCornerOffset) }
    }

    /// Rule: on a box corner without the stock along the gable end, the gable wall continues down
    /// as the box end wall in one panel, so there is no foot for it.
    var continuesGableWall: Bool {
        guard let options = boxCornerOptions, gableSide != nil else { return false }
        return !options.hasGableEndStock
    }

    /// Where the post's socket ends, measured from the eave hub's center.
    var postEnd: Double {
        -hubSize / 2 - hubSize - configuration.socketDepth
    }

    /// Rule: a gable wall that continues as the box end wall slides into a slot on the post's −X
    /// face, its outer wall flush with the gable side and sized like the gable slots, from the post's
    /// socket end along the box hub up to the eave hub's underside, where the gable slots end.
    var postGableSlot: PanelSlot? {
        guard continuesGableWall, let side = gableSide else { return nil }
        let half = hubSize / 2
        let sizing = gablePanelSizing
        return PanelSlot(
            face: .minX,
            flushEdge: side,
            length: postEnd...(-half),
            faceDistance: half,
            edgeDistance: half,
            slotWidth: sizing.slotWidth,
            wallThickness: sizing.wallThickness,
            wallHeight: sizing.slotDepth
        )
    }

    // MARK: - Side wall up to the eave beam

    /// Rule: without the stock along the eave, the panel between the eave direction and the post is
    /// the box's side wall reaching up to the eave beam, because the eave beam then closes the box's
    /// side at the top. It is requested like a panel between those arms.
    var eaveWallPair: ArmPair? {
        guard let options = boxCornerOptions, !options.hasEaveStock else { return nil }
        let pair = ArmPair(options.eaveDirection, .minZ)
        return options.panelSlots.betweenArms.contains(pair) ? pair : nil
    }

    /// Size of the side wall and its slots: its own thickness if set, the shared one otherwise.
    var eaveWallSizing: PanelSizing? {
        guard let pair = eaveWallPair, let options = boxCornerOptions else { return nil }
        return PanelSizing(
            dimensions: dimensions,
            panelThickness: options.panelSlots.betweenArmsThicknesses[pair] ?? options.panelSlots.panelThickness,
            slotDepth: options.panelSlots.wallHeight
        )
    }

    /// Rule: the side wall slides into a slot on the post's face towards the eave, from the post's
    /// socket end along the box hub up to the eave hub's underside, and into a slot under the eave
    /// beam socket, from the hub face to the socket end. Both are flush with +X, the box's outside,
    /// and meet as one L-shaped slot, like a panel between two arms.
    var eaveWallSlots: [PanelSlot] {
        guard let pair = eaveWallPair, let sizing = eaveWallSizing else { return [] }
        let half = hubSize / 2
        let direction = pair.first
        let slot = { (face: DirectionalAxis<D3>, length: ClosedRange<Double>) in
            PanelSlot(
                face: face,
                flushEdge: .maxX,
                length: length,
                faceDistance: half,
                edgeDistance: half,
                slotWidth: sizing.slotWidth,
                wallThickness: sizing.wallThickness,
                wallHeight: sizing.slotDepth
            )
        }
        var slots = [slot(direction, postEnd...(-half))]
        if configuration.beamArms.contains(direction) {
            slots.append(slot(.minZ, direction.span(from: direction.sign * half, length: configuration.socketDepth)))
        }
        return slots
    }

    /// The side wall as reference: from the post's socket end up to the eave beam, reaching
    /// `length` along the eave from the hub face, half the clearance inside its outer slot wall.
    func eaveWallPiece(length: Double) -> (any Geometry3D)? {
        guard let pair = eaveWallPair, let sizing = eaveWallSizing else { return nil }
        let half = hubSize / 2
        let outer = half - sizing.wallThickness - dimensions.clearance / 2
        return BoundingBox3D { axis in
            switch axis {
            case .x: DirectionalAxis<D3>.minX.span(from: outer, length: sizing.panelThickness)
            case .y: pair.first.span(from: pair.first.sign * half, length: length)
            default: postEnd...(-half)
            }
        }.solid
    }

    /// The box part's stock, each piece reaching `length` out of its socket.
    func boxCornerStockPieces(length: Double) -> [any Geometry3D] {
        guard let layout = boxCornerLayout, length > 0 else { return [] }
        return layout.stockPieces(length: length).map { $0.translated(boxCornerOffset) }
    }

    /// The panels between the box part's arms, and the lower part of a gable wall that continues
    /// as the box end wall: from the post's socket end up to the top of the gable panel's vertical
    /// edge, reaching `length` towards −X from half the clearance off the hub.
    func boxCornerPanelPieces(length: Double) -> [any Geometry3D] {
        guard let layout = boxCornerLayout else { return [] }
        var pieces = layout.panelPieces(length: length, height: length).map { $0.translated(boxCornerOffset) }
        if let wall = eaveWallPiece(length: length) {
            pieces.append(wall)
        }
        if continuesGableWall, let side = gableSide {
            let half = hubSize / 2
            let gap = dimensions.clearance / 2
            let sizing = gablePanelSizing
            let inner = side.sign * (half - sizing.wallThickness - gap)
            pieces.append(BoundingBox3D { axis in
                switch axis {
                case .x: DirectionalAxis<D3>.minX.span(from: -half - gap, length: length)
                case .y: side.opposite.span(from: inner, length: sizing.panelThickness)
                default: postEnd...(-half + gableBaseLift + gablePanelEdge)
                }
            }.solid)
        }
        return pieces
    }

    /// How much longer a gable panel that continues as the box end wall is, in its height and its
    /// vertical edges, for a box `boxHeight` high over its connectors: its bottom edge lies on the
    /// lower corners' hub faces, one hub above the box's bottom, and the gable part starts the
    /// foot's lift above the box's top.
    func gableWallExtension(boxHeight: Double) -> Double {
        boxHeight - hubSize + gableBaseLift
    }
}
