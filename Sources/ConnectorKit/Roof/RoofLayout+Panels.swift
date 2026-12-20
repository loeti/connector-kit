import Cadova

/// Roof panel slots and gable panel slots on the rafters. See the `panel-slots` spec.
///
/// Every slot is a ``PanelSlot`` built in a rafter socket's own frame, along ±X before the
/// rotation, and rotated about Y together with the socket. In that frame local +Z is the roof's
/// outer side for every rafter.
public extension RoofLayout {
    /// Panel and slot sizes from the shared panel sizing rules, for the shared panel thickness.
    var panelSizing: PanelSizing {
        panelSizing(thickness: configuration.panels.panelThickness)
    }

    /// Rule: the roof panels use their own thickness if set, the shared one otherwise; the cap
    /// applies either way.
    var roofPanelSizing: PanelSizing {
        panelSizing(thickness: configuration.panels.roofPanelThickness ?? configuration.panels.panelThickness)
    }

    /// Rule: the gable panel uses its own thickness if set, the shared one otherwise; the cap
    /// applies either way.
    var gablePanelSizing: PanelSizing {
        panelSizing(thickness: configuration.panels.gablePanelThickness ?? configuration.panels.panelThickness)
    }

    private func panelSizing(thickness: Double?) -> PanelSizing {
        PanelSizing(dimensions: dimensions, panelThickness: thickness, slotDepth: configuration.panels.slotDepth)
    }

    /// Rule: the gable side is chosen explicitly; an eave connector on a corner shoe or a box
    /// corner uses its gable side, because the gable wall must be on the same box end.
    var gableSide: DirectionalAxis<D3>? {
        guard configuration.panels.gableSide != nil else { return nil }
        if let shoe = cornerShoeOptions {
            return shoe.gableSide
        }
        if let box = boxCornerOptions {
            return box.gableSide
        }
        return configuration.panels.gableSide
    }

    /// Faces of a rafter socket that get a roof panel slot: those towards a beam arm, because the
    /// roof panel lies between rafter and beam.
    var roofPanelFaces: [DirectionalAxis<D3>] {
        guard configuration.panels.roofPanels else { return [] }
        return configuration.beamArms
    }

    // MARK: - Where roof slots and panels start

    /// Range across a rafter's outer side, measured from its axis, taken by a roof panel slot's
    /// two walls: from the inner wall to the outer face.
    var roofSlotRange: ClosedRange<Double> {
        let half = dimensions.outerWidth / 2
        let sizing = roofPanelSizing
        return (half - 2 * sizing.wallThickness - sizing.slotWidth)...half
    }

    /// Range across a rafter's outer side taken by the roof panel: half the clearance inside the
    /// outer wall, then the panel thickness further in.
    var roofPanelRange: ClosedRange<Double> {
        let sizing = roofPanelSizing
        let outer = dimensions.outerWidth / 2 - sizing.wallThickness - dimensions.clearance / 2
        return (outer - sizing.panelThickness)...outer
    }

    /// Rule: a roof panel slot starts where its walls clear the beam socket's outline, the square
    /// of the hub around the beam axis, and no closer to the hub than the rafter's stop.
    func roofSlotStart(for rafter: Rafter) -> Double {
        max(stopDistance, farthestReach(of: roofSlotRange, along: rafter) ?? stopDistance)
    }

    /// Rule: a roof panel ends half the clearance past the beam socket's outline, and no closer to
    /// the hub than the rafter's stop.
    func roofPanelEnd(for rafter: Rafter) -> Double {
        max(stopDistance, farthestReach(of: roofPanelRange, along: rafter) ?? stopDistance) + dimensions.clearance / 2
    }

    /// How far along the rafter the beam socket's square outline reaches within a range across
    /// the rafter's outer side, or `nil` if the range misses it. In the rafter's plane, s runs
    /// along the rafter and n along its outer side; the largest s of the square within the strip
    /// lies on a corner of the square or where a strip edge crosses a side of the square.
    func farthestReach(of strip: ClosedRange<Double>, along rafter: Rafter) -> Double? {
        let half = hubSize / 2
        let along = rafter.vector
        let outerX: Double = sin(rafter.rotation)
        let outerZ: Double = cos(rafter.rotation)
        let epsilon = 1e-9

        // Corners of the square, then where each strip edge crosses a side of it
        var points: [Vector2D] = []
        for x in [-half, half] {
            for z in [-half, half] {
                points.append(Vector2D(x, z))
            }
        }
        for edge in [strip.lowerBound, strip.upperBound] {
            for side in [-half, half] {
                if abs(outerZ) > epsilon {
                    points.append(Vector2D(side, (edge - outerX * side) / outerZ))
                }
                if abs(outerX) > epsilon {
                    points.append(Vector2D((edge - outerZ * side) / outerX, side))
                }
            }
        }

        var farthest: Double?
        for point in points {
            let n: Double = outerX * point.x + outerZ * point.y
            let onSquare = abs(point.x) <= half + epsilon && abs(point.y) <= half + epsilon
            let inStrip = n >= strip.lowerBound - epsilon && n <= strip.upperBound + epsilon
            guard onSquare && inStrip else { continue }
            let s: Double = along.x * point.x + along.z * point.y
            farthest = max(farthest ?? s, s)
        }
        return farthest
    }

    // MARK: - Slots

    /// Range along a rafter socket's local axis from `start` to the socket end.
    func alongSocket(_ rafter: Rafter, from start: Double) -> ClosedRange<Double> {
        let end = stopDistance + configuration.socketDepth
        return rafter.direction.sign > 0 ? start...end : -end...(-start)
    }

    /// Rule: one roof panel slot per rafter face towards a beam arm, its outer wall flush with the
    /// roof's outer side, from where it clears the beam socket to the socket end.
    func roofPanelSlots(for rafter: Rafter) -> [PanelSlot] {
        let half = dimensions.outerWidth / 2
        let sizing = roofPanelSizing
        return roofPanelFaces.map { face in
            PanelSlot(
                face: face,
                flushEdge: .maxZ,
                length: alongSocket(rafter, from: roofSlotStart(for: rafter)),
                faceDistance: half,
                edgeDistance: half,
                slotWidth: sizing.slotWidth,
                wallThickness: sizing.wallThickness,
                wallHeight: sizing.slotDepth
            )
        }
    }

    /// Rule: with a gable panel, each rafter carries a slot on its underside, its outer wall flush
    /// with the gable side, from the stop to the socket end.
    func gableSlot(for rafter: Rafter) -> PanelSlot? {
        guard let side = gableSide else { return nil }
        let half = dimensions.outerWidth / 2
        let sizing = gablePanelSizing
        return PanelSlot(
            face: .minZ,
            flushEdge: side,
            length: alongSocket(rafter, from: stopDistance),
            faceDistance: half,
            edgeDistance: half,
            slotWidth: sizing.slotWidth,
            wallThickness: sizing.wallThickness,
            wallHeight: sizing.slotDepth
        )
    }

    /// Rule: an eave connector with a gable panel has a foot under the panel's lower corner: a plate
    /// as thick as the socket wall on the hub's underside plane, reaching the socket depth towards
    /// the rafter and as wide as the gable slot, so the gable panel stands on the roof and lifts off
    /// with it. On a corner shoe it lies on the top of the box corner's socket along X; on a box
    /// corner it joins that socket, and without it the gable wall continues down instead.
    var gableFoot: (any Geometry3D)? {
        guard configuration.kind == .eave, let side = gableSide, !continuesGableWall else { return nil }
        let half = hubSize / 2
        let sizing = gablePanelSizing
        let across = side.opposite.span(from: side.sign * half, length: 2 * sizing.wallThickness + sizing.slotWidth)
        return BoundingBox3D(
            minimum: Vector3D(-half - configuration.socketDepth, across.lowerBound, -half),
            maximum: Vector3D(-half, across.upperBound, -half + sizing.wallThickness)
        ).solid
    }

    /// How far the gable panel's base lies above the hub's underside: on the feet, half the
    /// clearance above their top.
    var gableBaseLift: Double { panelSizing.wallThickness + dimensions.clearance / 2 }

    /// All panel slots of a rafter, in the socket's own frame.
    func panelSlots(for rafter: Rafter) -> [PanelSlot] {
        roofPanelSlots(for: rafter) + [gableSlot(for: rafter)].compactMap { $0 }
    }

    /// Rule: a rafter screw on the face with the gable slot goes like any screw on a slotted face:
    /// in the slot, so the screw head sits between the slot walls, or on the free part beside a
    /// thin panel's slot.
    var rafterScrewOffset: Double {
        guard let side = gableSide else { return 0 }
        let sizing = gablePanelSizing
        return PanelSizing.screwOffset(
            faceWidth: dimensions.outerWidth,
            slotWidth: sizing.slotWidth,
            wallThickness: sizing.wallThickness,
            flushSign: side.sign
        )
    }

    // MARK: - Reference panels

    /// Pieces of the panels in a rafter's slots, in the socket's frame: the roof panel from its end
    /// out to `length` along the rafter and `width` beside it, the gable panel `height` below it.
    func panelPieces(for rafter: Rafter, length: Double, width: Double, height: Double) -> [any Geometry3D] {
        let half = dimensions.outerWidth / 2
        let gap = dimensions.clearance / 2
        let sizing = gablePanelSizing
        var pieces: [any Geometry3D] = []

        for face in roofPanelFaces {
            let end = roofPanelEnd(for: rafter)
            let range = roofPanelRange
            pieces.append(BoundingBox3D { axis in
                switch axis {
                case .x: rafter.direction.span(from: rafter.direction.sign * end, length: length)
                case .y: face.span(from: face.sign * (half + gap), length: width)
                default: range
                }
            }.solid)
        }
        var rotated = pieces.map { $0.rotated(y: rafter.rotation) }
        if let side = gableSide {
            let inner = side.sign * (half - sizing.wallThickness - gap)
            let piece = BoundingBox3D { axis in
                switch axis {
                case .x: rafter.direction.span(from: rafter.direction.sign * stopDistance, length: length)
                case .y: side.opposite.span(from: inner, length: sizing.panelThickness)
                default: (-half - height)...(-half - gap)
                }
            }.solid.rotated(y: rafter.rotation)
            let reach = length + stopDistance + half + height
            if configuration.kind == .ridge {
                // On the ridge, the gable panel's apex lies between the two rafters: each piece ends
                // at the center plane, where the other rafter's half of the panel begins
                let ownSide = BoundingBox3D { axis in
                    axis == .x ? rafter.direction.span(from: 0, length: reach) : -reach...reach
                }.solid
                rotated.append(piece.intersecting { ownSide })
            } else {
                // At the eave, the panel stands on the foot
                let base = -half + gableBaseLift
                let aboveFoot = BoundingBox3D(minimum: Vector3D(-reach, -reach, base), maximum: Vector3D(reach, reach, reach)).solid
                rotated.append(piece.intersecting { aboveFoot })
            }
        }
        return rotated
    }

    // MARK: - Panel sizes

    /// The same roof with the other connector kind, for sizes that depend on both ends.
    func sibling(_ kind: RoofConnectorKind) -> RoofLayout {
        var other = configuration
        other.kind = kind
        if kind == .ridge { other.support = .none }
        return RoofLayout(configuration: other, clearance: clearance)
    }

    /// Length of a roof panel along the rafters: the distance between eave and ridge hub centers
    /// along the rafter, minus the panel's ends at both.
    func roofPanelLength(boxWidth: Double) -> Double {
        let eave = sibling(.eave)
        let ridge = sibling(.ridge)
        return eaveToRidgeRun(boxWidth: boxWidth) / cos(pitch)
            - eave.roofPanelEnd(for: eave.rafters[0])
            - ridge.roofPanelEnd(for: ridge.rafters[0])
    }

    /// Half the outer size plus half the clearance: how far the gable panel's sloped edges lie
    /// below the rafter axes.
    var gableEdgeOffset: Double { dimensions.outerWidth / 2 + dimensions.clearance / 2 }

    /// Base of the gable panel: between the eave hubs, half the clearance off each.
    func gablePanelBase(boxWidth: Double) -> Double {
        boxWidth - 2 * hubSize - dimensions.clearance
    }

    /// Height of the gable panel's vertical edges, where it passes the eave hubs, from its base on
    /// the feet.
    var gablePanelEdge: Double {
        hubSize / 2 + (hubSize / 2 + dimensions.clearance / 2) * tan(pitch) - gableEdgeOffset / cos(pitch) - gableBaseLift
    }

    /// Height of the gable panel from its base on the feet to its apex.
    func gablePanelHeight(boxWidth: Double) -> Double {
        eaveToRidgeRun(boxWidth: boxWidth) * tan(pitch) - gableEdgeOffset / cos(pitch) + hubSize / 2 - gableBaseLift
    }
}
