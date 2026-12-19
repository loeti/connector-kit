import Cadova

/// Walls hanging down from `top` around side faces of a part below, so a part standing on it can't
/// slide sideways but lifts off. Each wall lies `gap` outside the footprint's bound on its face
/// (±X or ±Y) and runs along the footprint's other range; next to a neighbouring wall it reaches
/// that wall's outside, so two walls close the corner. A collar above `top`, twice as high as the
/// walls are thick so the joint isn't a weak spot, bridges the gap from the footprint to the walls.
public struct Shoe: Geometry3D {
    /// Extent of the part above along X, at `top`.
    public let footprintX: ClosedRange<Double>
    /// Extent of the part above along Y, at `top`.
    public let footprintY: ClosedRange<Double>
    /// The faces with a wall: any of ±X and ±Y.
    public let walls: Set<DirectionalAxis<D3>>
    /// Gap between a wall and the face it holds: half the clearance.
    public let gap: Double
    public let wallThickness: Double
    /// How far the walls reach down from `top`.
    public let depth: Double
    public let top: Double

    public init(
        footprintX: ClosedRange<Double>,
        footprintY: ClosedRange<Double>,
        walls: Set<DirectionalAxis<D3>>,
        gap: Double,
        wallThickness: Double,
        depth: Double,
        top: Double
    ) {
        precondition(walls.allSatisfy { $0.axis != .z }, "Shoe walls go on ±X or ±Y")
        precondition(depth > 0, "A shoe needs some depth")
        self.footprintX = footprintX
        self.footprintY = footprintY
        self.walls = walls
        self.gap = gap
        self.wallThickness = wallThickness
        self.depth = depth
        self.top = top
    }

    /// Height of the collar above `top`: twice the wall thickness.
    public var collarHeight: Double { 2 * wallThickness }

    func footprint(along axis: Axis3D) -> ClosedRange<Double> {
        axis == .x ? footprintX : footprintY
    }

    /// Where the face of a wall lies: the footprint's bound in the wall's direction.
    func facePosition(of wall: DirectionalAxis<D3>) -> Double {
        let range = footprint(along: wall.axis)
        return wall.axisDirection == .positive ? range.upperBound : range.lowerBound
    }

    /// Range across the wall from `start` (distance outside the face) to the wall's outside.
    func range(of wall: DirectionalAxis<D3>, from start: Double) -> ClosedRange<Double> {
        let face = facePosition(of: wall)
        let outer = gap + wallThickness
        return wall.axisDirection == .positive ? (face + start)...(face + outer) : (face - outer)...(face - start)
    }

    /// Range along the wall: the footprint along the other axis, out to the outside of a
    /// neighbouring wall.
    func run(of wall: DirectionalAxis<D3>) -> ClosedRange<Double> {
        let other: Axis3D = wall.axis == .x ? .y : .x
        let range = footprint(along: other)
        let outer = gap + wallThickness
        let lower = walls.contains(DirectionalAxis(axis: other, towards: .negative)) ? range.lowerBound - outer : range.lowerBound
        let upper = walls.contains(DirectionalAxis(axis: other, towards: .positive)) ? range.upperBound + outer : range.upperBound
        return lower...upper
    }

    public var body: any Geometry3D {
        let wallZ = (top - depth)...top
        let collarZ = top...(top + collarHeight)
        for wall in [DirectionalAxis<D3>.minX, .maxX, .minY, .maxY] where walls.contains(wall) {
            let along = run(of: wall)
            // The wall, then its collar from the face out
            box(wall, across: range(of: wall, from: gap), along: along, z: wallZ)
            box(wall, across: range(of: wall, from: 0), along: along, z: collarZ)
        }
    }

    func box(_ wall: DirectionalAxis<D3>, across: ClosedRange<Double>, along: ClosedRange<Double>, z: ClosedRange<Double>) -> any Geometry3D {
        let x = wall.axis == .x ? across : along
        let y = wall.axis == .x ? along : across
        return BoundingBox3D(minimum: Vector3D(x.lowerBound, y.lowerBound, z.lowerBound), maximum: Vector3D(x.upperBound, y.upperBound, z.upperBound)).solid
    }
}
