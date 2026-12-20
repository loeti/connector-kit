import Cadova

/// Panel slots: along a straight connector, and between perpendicular arms. See the
/// `panel-slots` spec.
public extension ConnectorLayout {
    /// Every panel slot of the connector: those on side faces of a straight connector and those of
    /// panels between arms.
    var panelSlots: [PanelSlot] {
        sideFaceSlots + cornerPanelSlots
    }

    /// Rule: only a straight connector with arms carries panel slots, at most one per side face
    /// along the stock axis. Each slot runs along the whole connector, is as wide as the panel plus
    /// the clearance, has walls as thick as the socket wall, and its outer wall is flush with the
    /// outside edge of its face (see ``outsideEdge(of:among:stockAxis:)``).
    var sideFaceSlots: [PanelSlot] {
        // No arms, or arms on more than one axis: there is no stock axis, so no slots
        guard let axis = straightAxis else { return [] }
        let faces = sideFaceSlotFaces

        return faces.map { face in
            let sizing = panelSizing(for: face)
            return PanelSlot(
                face: face,
                flushEdge: Self.outsideEdge(of: face, among: faces, stockAxis: axis),
                length: extent(along: axis),
                faceDistance: dimensions.outerWidth / 2,    // Square stock: faces and edges
                edgeDistance: dimensions.outerWidth / 2,    // are equally far from the axis
                slotWidth: sizing.slotWidth,
                wallThickness: sizing.wallThickness,
                wallHeight: sizing.slotDepth
            )
        }
    }

    /// The side faces that carry a slot: only on a straight connector with arms, only faces along
    /// the stock axis, each once.
    var sideFaceSlotFaces: [DirectionalAxis<D3>] {
        guard let axis = straightAxis else { return [] }
        var seen: Set<DirectionalAxis<D3>> = []
        return configuration.panelSlots.faces.filter { $0.axis != axis && seen.insert($0).inserted }
    }

    /// The requested pairs of arms that hold a panel: both arms exist. Each pair once.
    var cornerPanelPairs: [ArmPair] {
        let possible = Set(arms.panelPairs)
        var seen: Set<ArmPair> = []
        return configuration.panelSlots.betweenArms.filter { possible.contains($0) && seen.insert($0).inserted }
    }

    /// Rule: a panel between two arms gets a slot on each arm, on its face towards the other arm,
    /// from the hub face to the socket end. Both slots are flush with the same side (see
    /// ``cornerSide(for:)``), so they meet as one L-shaped slot in the corner. If the pair has a gusset, it
    /// replaces the outer walls of both slots.
    var cornerPanelSlots: [PanelSlot] {
        // Pairs that have a gusset; it replaces the outer wall of their slots
        let braced = Set(gussets.map { ArmPair($0.first, $0.second) })
        
        return cornerPanelPairs.flatMap { pair -> [PanelSlot] in
            let side = cornerSide(for: pair)
            let sizing = panelSizing(for: pair)
            return [(pair.first, pair.second), (pair.second, pair.first)].map { arm, towards in
                let hubFace = arm.sign * hubLength(along: arm.axis) / 2
                return PanelSlot(
                    face: towards,
                    flushEdge: side,
                    length: arm.span(from: hubFace, length: configuration.socketDepth),
                    faceDistance: dimensions.outerWidth / 2,
                    edgeDistance: dimensions.outerWidth / 2,
                    slotWidth: sizing.slotWidth,
                    wallThickness: sizing.wallThickness,
                    wallHeight: sizing.slotDepth,
                    drawsOuterWall: !braced.contains(pair)
                )
            }
        }
    }

    /// Rule: the side a panel between two arms sits flush with is the outer side, where the gusset
    /// sits. If the third axis has arms in both directions there is none; then it is the − side,
    /// like a gusset with no arm along the third axis.
    func cornerSide(for pair: ArmPair) -> DirectionalAxis<D3> {
        outerSide(along: pair.normal) ?? DirectionalAxis(axis: pair.normal, towards: .negative)
    }

    /// The outer side along an axis: a fixed outer side if the configuration has one on that axis,
    /// otherwise the side that follows from the arms (see ``ArmSet/outerSide(along:)``).
    func outerSide(along axis: Axis3D) -> DirectionalAxis<D3>? {
        configuration.fixedOuterSides.first { $0.axis == axis } ?? arms.outerSide(along: axis)
    }

    /// The outer sides of an arm: where the gussets and corner panels of its pairs sit flush.
    /// They face the outside of a frame or box.
    func outerSides(of arm: Arm) -> Set<DirectionalAxis<D3>> {
        let pairs = Set(gussets.map { ArmPair($0.first, $0.second) }).union(cornerPanelPairs)
        return Set(pairs.filter { $0.first == arm.direction || $0.second == arm.direction }.map { cornerSide(for: $0) })
    }

    /// The slot on an arm's face, if any: a slot on that face whose length runs along the arm and
    /// overlaps its socket.
    func panelSlot(on face: DirectionalAxis<D3>, of arm: Arm) -> PanelSlot? {
        let socketRange = arm.direction.span(
            from: arm.direction.sign * hubLength(along: arm.direction.axis) / 2,
            length: configuration.socketDepth
        )
        return panelSlots.first { slot in
            slot.face == face
                && slot.face.axis.third(with: slot.flushEdge.axis) == arm.direction.axis
                && slot.length.overlaps(socketRange)
        }
    }

    /// Rule: with exactly one slot on a neighbouring face, the outside edge faces away from it, so
    /// the two panels form a box corner with the stock inside. Otherwise it is the edge in the
    /// positive direction across the face, so opposite slots line up as one wall.
    static func outsideEdge(
        of face: DirectionalAxis<D3>,
        among faces: [DirectionalAxis<D3>],
        stockAxis: Axis3D
    ) -> DirectionalAxis<D3> {
        let neighbours = faces.filter { $0.axis != face.axis }
        if neighbours.count == 1 {
            return neighbours[0].opposite
        }
        return DirectionalAxis(axis: face.axis.third(with: stockAxis), towards: .positive)
    }

    /// Where a screw goes across a slotted face, measured from the stock axis along the flush
    /// edge's axis: in the slot or on the free part beside it, whichever is wider.
    func screwOffset(on slot: PanelSlot) -> Double {
        PanelSizing.screwOffset(
            faceWidth: 2 * slot.edgeDistance,
            slotWidth: slot.slotWidth,
            wallThickness: slot.wallThickness,
            flushSign: slot.flushEdge.sign
        )
    }

    /// Panel and slot sizes from the shared panel sizing rules, for a panel without its own
    /// thickness.
    var panelSizing: PanelSizing {
        panelSizing(thickness: configuration.panelSlots.panelThickness)
    }

    /// Rule: the panel on a face uses its own thickness if set, the shared one otherwise; the cap
    /// applies either way.
    func panelSizing(for face: DirectionalAxis<D3>) -> PanelSizing {
        panelSizing(thickness: configuration.panelSlots.faceThicknesses[face] ?? configuration.panelSlots.panelThickness)
    }

    /// Rule: the panel between a pair of arms uses its own thickness if set, the shared one
    /// otherwise; the cap applies either way.
    func panelSizing(for pair: ArmPair) -> PanelSizing {
        panelSizing(thickness: configuration.panelSlots.betweenArmsThicknesses[pair] ?? configuration.panelSlots.panelThickness)
    }

    private func panelSizing(thickness: Double?) -> PanelSizing {
        PanelSizing(dimensions: dimensions, panelThickness: thickness, slotDepth: configuration.panelSlots.wallHeight)
    }

    /// Shared panel thickness that applies: half the socket's outer size unless set, never more
    /// than the stock size, so the slot is never wider than the face.
    var panelThickness: Double { panelSizing.panelThickness }

    /// Slot depth that applies: half the stock size unless set.
    var panelSlotDepth: Double { panelSizing.slotDepth }
}

public extension ConnectorLayout {
    /// The panels in the slots, as a reference for display and fit tests.
    func panelPieces(length: Double, height: Double) -> [any Geometry3D] {
        sideFacePanelPieces(length: length, height: height) + cornerPanelPieces(length: length)
    }

    /// The panel in each side-face slot: centered in its slot, standing `height` out of the face,
    /// covering the connector along the stock and continuing `length` beyond the hub on each side
    /// that has an arm, like the stock.
    func sideFacePanelPieces(length: Double, height: Double) -> [any Geometry3D] {
        guard let axis = straightAxis else { return [] }
        let hubHalf = hubLength(along: axis) / 2
        let extent = extent(along: axis)
        let along = (arms.hasArm(towards: DirectionalAxis(axis: axis, towards: .negative)) ? -(hubHalf + length) : extent.lowerBound)
            ... (arms.hasArm(towards: DirectionalAxis(axis: axis, towards: .positive)) ? hubHalf + length : extent.upperBound)

        return sideFaceSlots.map { slot in
            // Half the clearance inside the outer wall, then the panel thickness further in
            let edge = slot.flushEdge.sign * slot.edgeDistance
            let start = edge - slot.flushEdge.sign * (slot.wallThickness + dimensions.clearance / 2)

            return BoundingBox3D { boxAxis in
                switch boxAxis {
                case slot.flushEdge.axis: slot.flushEdge.opposite.span(from: start, length: panelSizing(for: slot.face).panelThickness)
                case slot.face.axis: slot.face.span(from: slot.face.sign * slot.faceDistance, length: height)
                default: along
                }
            }.solid
        }
    }

    /// The panel between each pair of arms: from the socket faces it rests against out to
    /// `length` beyond the hub along both arms, half the clearance inside the outer wall.
    func cornerPanelPieces(length: Double) -> [any Geometry3D] {
        cornerPanelPairs.map { pair in
            let side = cornerSide(for: pair)
            let start = side.sign * (dimensions.outerWidth / 2 - dimensions.wallThickness - dimensions.clearance / 2)

            return BoundingBox3D { axis in
                switch axis {
                case pair.first.axis:
                    pair.first.span(from: pair.first.sign * hubLength(along: axis) / 2, length: length)
                case pair.second.axis:
                    pair.second.span(from: pair.second.sign * hubLength(along: axis) / 2, length: length)
                default:
                    side.opposite.span(from: start, length: panelSizing(for: pair).panelThickness)
                }
            }.solid
        }
    }
}
