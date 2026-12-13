import Cadova

/// Two parallel walls on the outside of a socket face, forming a slot that a panel slides into
/// along the stock.
///
/// The walls stand `wallHeight` out of `face` and run along the stock axis over `length`. The
/// outer wall is flush with the face's edge towards `flushEdge`; the inner wall is `slotWidth`
/// further in. The stock axis is the axis that is neither `face` nor `flushEdge`.
public struct PanelSlot: Geometry3D {
    /// Face the walls stand on.
    public let face: DirectionalAxis<D3>
    /// Edge of the face the outer wall is flush with.
    public let flushEdge: DirectionalAxis<D3>
    /// Extent of the walls along the stock axis.
    public let length: ClosedRange<Double>
    /// Distance of the face from the stock axis.
    public let faceDistance: Double
    /// Distance of the flush edge from the stock axis, across the face.
    public let edgeDistance: Double
    /// Inner width of the slot: panel thickness plus clearance.
    public let slotWidth: Double
    /// Thickness of each wall.
    public let wallThickness: Double
    /// How far the walls stand out of the face, which is the slot depth.
    public let wallHeight: Double
    /// Whether the wall at the flush edge is drawn. A gusset in the same plane can take its place.
    public let drawsOuterWall: Bool
    
    public init(
        face: DirectionalAxis<D3>,
        flushEdge: DirectionalAxis<D3>,
        length: ClosedRange<Double>,
        faceDistance: Double,
        edgeDistance: Double,
        slotWidth: Double,
        wallThickness: Double,
        wallHeight: Double,
        drawsOuterWall: Bool = true
    ) {
        precondition(face.axis != flushEdge.axis, "The flush edge must lie across the face")
        self.face = face
        self.flushEdge = flushEdge
        self.length = length
        self.faceDistance = faceDistance
        self.edgeDistance = edgeDistance
        self.slotWidth = slotWidth
        self.wallThickness = wallThickness
        self.wallHeight = wallHeight
        self.drawsOuterWall = drawsOuterWall
    }
    
    public var body: any Geometry3D {
        let edge = flushEdge.sign * edgeDistance
        let inwards = flushEdge.opposite

        if drawsOuterWall {
            // Outer wall, flush with the edge of the face
            wall(across: inwards.span(from: edge, length: wallThickness))
        }

        // Inner wall, on the far side of the slot
        wall(across: inwards.span(from: edge - flushEdge.sign * (wallThickness + slotWidth), length: wallThickness))
    }

    /// One wall: `across` is its range along the flush edge's axis; it stands `wallHeight` out of
    /// the face and runs along the whole `length`.
    private func wall(across: ClosedRange<Double>) -> any Geometry3D {
        BoundingBox3D { axis in
            switch axis {
            case flushEdge.axis: across
            case face.axis: face.span(from: face.sign * faceDistance, length: wallHeight)
            default: length
            }
        }.solid
    }
}


extension PanelSlot {
    /// Slot on +Z of an extension along Y, flush with the +X edge. The socket underneath is
    /// shown as reference only.
    @GeometryBuilder3D
    package static var preview: any Geometry3D {
        let dimensions = PreviewDefaults.socketDimensions
        let length = 2 * PreviewDefaults.socketDepth + 1    // two sockets and the stop lip

        PanelSlot(
            face: .maxZ,
            flushEdge: .maxX,
            length: -length / 2...length / 2,
            faceDistance: dimensions.outerWidth / 2,
            edgeDistance: dimensions.outerWidth / 2,
            slotWidth: dimensions.outerWidth - 2 * dimensions.wallThickness,
            wallThickness: dimensions.wallThickness,
            wallHeight: dimensions.outerWidth,
            drawsOuterWall: true
        )
        .adding {
            // Socket the slot sits on, as context
            Socket(dimensions: dimensions, depth: length, direction: .maxY, start: -length / 2)
                .inBackground()
        }
    }
}
