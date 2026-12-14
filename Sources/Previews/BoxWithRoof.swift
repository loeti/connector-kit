import Cadova
import ConnectorKit

/// A box of 600 × 800 × 400 over its outside, with a thick floor, thinner walls on the four sides, and a
/// removable gable roof at 30°: the gables stand on corner shoes on the box's top corners, flush with
/// the box ends, and one intermediate rafter pair in the middle sits on saddles. Roof panels fill
/// the fields between the rafters and gable walls close the ends. Stock, walls and panels are
/// reference geometry; every connector is printable.
///
/// Stock and wall sizes follow the cut-length rules, so the preview also checks that the parts
/// meet where the rules say they do.
enum BoxWithRoof {
    static let width = 600.0
    static let length = 800.0
    static let height = 400.0
    static let pitch: Angle = 30°
    static let wallThickness = 6.0
    static let floorThickness = 12.0

    @GeometryBuilder3D
    static var preview: any Geometry3D {
        let stockPart = Part("Stock", semantic: .context, color: Color(red: 0.80, green: 0.65, blue: 0.45))
        let wallPart = Part("Walls", semantic: .context, color: Color(red: 0.62, green: 0.78, blue: 0.88, alpha: 0.6))

        boxConnectors
            .adding {
                boxStock.inPart(stockPart)
                walls.inPart(wallPart)
                roofConnectors(stockPart: stockPart)
                roofPanels.inPart(wallPart)
                gableWalls.inPart(wallPart)
            }
            .withTolerance(PreviewDefaults.clearance)
    }

    // MARK: - Dimensions

    static var socket: SocketSpec { PreviewDefaults.socket }
    static var hub: Double { PreviewDefaults.socketDimensions.outerWidth }
    static var stock: Double { PreviewDefaults.socketDimensions.stock.width }
    static var depth: Double { PreviewDefaults.socketDepth }

    /// Centers of the box's stock: half a hub inside the outer faces.
    static var stockX: Double { width / 2 - hub / 2 }
    static var stockY: Double { length / 2 - hub / 2 }
    static var bottomZ: Double { hub / 2 }
    static var topZ: Double { height - hub / 2 }

    // MARK: - Box

    @GeometryBuilder3D
    static var boxConnectors: any Geometry3D {
        for sx in [-1.0, 1.0] {
            for sy in [-1.0, 1.0] {
                for isTop in [false, true] {
                    corner(sx: sx, sy: sy, isTop: isTop)
                }
            }
        }
    }

    /// Corner with its arms pointing into the box; it holds the floor (bottom corners only), thicker
    /// than the two side walls it also holds.
    static func corner(sx: Double, sy: Double, isTop: Bool) -> any Geometry3D {
        let x: DirectionalAxis<D3> = sx > 0 ? .minX : .maxX
        let y: DirectionalAxis<D3> = sy > 0 ? .minY : .maxY
        let z: DirectionalAxis<D3> = isTop ? .minZ : .maxZ
        let floor = ArmPair(x, y)
        var pairs = [ArmPair(x, z), ArmPair(y, z)]
        if !isTop { pairs.append(floor) }

        let configuration = ConnectorConfiguration(
            socket: socket,
            socketDepth: depth,
            arms: [Arm(x), Arm(y), Arm(z)],
            screw: PreviewDefaults.screw,
            gussets: .quarterDisc(overhang: 8),
            panelSlots: PanelSlots(betweenArms: pairs, panelThickness: wallThickness, betweenArmsThicknesses: [floor: floorThickness])
        )
        return Connector(configuration)
            .translated(x: sx * stockX, y: sy * stockY, z: isTop ? topZ : bottomZ)
    }

    /// The twelve pieces of box stock, each between the hubs of two corners.
    static var boxStock: any Geometry3D {
        let half = stock / 2
        let alongX = stockX - hub / 2
        let alongY = stockY - hub / 2
        var pieces: [any Geometry3D] = []
        for s1 in [-1.0, 1.0] {
            for z in [bottomZ, topZ] {
                // Along X and along Y
                pieces.append(box(x: -alongX...alongX, y: (s1 * stockY - half)...(s1 * stockY + half), z: (z - half)...(z + half)))
                pieces.append(box(x: (s1 * stockX - half)...(s1 * stockX + half), y: -alongY...alongY, z: (z - half)...(z + half)))
            }
            for s2 in [-1.0, 1.0] {
                // Uprights
                let x = s1 * stockX
                let y = s2 * stockY
                pieces.append(box(x: (x - half)...(x + half), y: (y - half)...(y + half), z: (bottomZ + hub / 2)...(topZ - hub / 2)))
            }
        }
        let finished = pieces
        return Union {
            for piece in finished {
                piece
            }
        }
    }

    static func box(x: ClosedRange<Double>, y: ClosedRange<Double>, z: ClosedRange<Double>) -> any Geometry3D {
        Box(x: x.upperBound - x.lowerBound, y: y.upperBound - y.lowerBound, z: z.upperBound - z.lowerBound)
            .translated(x: x.lowerBound, y: y.lowerBound, z: z.lowerBound)
    }

    /// A range from `start`, `length` long in the direction of `sign`.
    static func span(from start: Double, length: Double, sign: Double) -> ClosedRange<Double> {
        sign > 0 ? start...(start + length) : (start - length)...start
    }

    /// Floor and side walls, cut like the stock along their edges and resting in the corner slots,
    /// their outer face half the clearance inside the outer slot wall.
    static var walls: any Geometry3D {
        let dimensions = PreviewDefaults.socketDimensions
        let outer = dimensions.outerWidth / 2 - dimensions.wallThickness - dimensions.clearance / 2
        let alongX = stockX - hub / 2
        let alongY = stockY - hub / 2
        let z = (bottomZ + hub / 2)...(topZ - hub / 2)

        // Floor
        var pieces: [any Geometry3D] = [
            box(x: -alongX...alongX, y: -alongY...alongY, z: span(from: bottomZ - outer, length: floorThickness, sign: 1))
        ]
        for s in [-1.0, 1.0] {
            // Front and back, left and right: from the outer face inwards
            pieces.append(box(x: -alongX...alongX, y: span(from: s * (stockY + outer), length: wallThickness, sign: -s), z: z))
            pieces.append(box(x: span(from: s * (stockX + outer), length: wallThickness, sign: -s), y: -alongY...alongY, z: z))
        }
        let finished = pieces
        return Union {
            for piece in finished {
                piece
            }
        }
    }

    // MARK: - Roof

    /// The gables stand on the box's top corners.
    static var gableY: Double { stockY }

    /// Every eave connector's hub stands on the height of the corners' top.
    static var eaveZ: Double { topZ + hub }

    @GeometryBuilder3D
    static func roofConnectors(stockPart: Part) -> any Geometry3D {
        let roof = RoofLayout(configuration: roofConfiguration(.ridge, arms: [.minY, .maxY]), clearance: PreviewDefaults.clearance)
        let ridgeZ = eaveZ + roof.ridgeHeight(boxWidth: width)
        let rafterLength = roof.rafterCutLength(boxWidth: width)
        // Each beam piece reaches halfway between two rafter pairs
        let beamLength = (gableY - hub) / 2

        let positions: [(Double, [DirectionalAxis<D3>])] = [(-gableY, [.maxY]), (0, [.minY, .maxY]), (gableY, [.minY])]
        for (y, arms) in positions {
            // Ridge
            let gable: DirectionalAxis<D3>? = y == 0 ? nil : (y < 0 ? .minY : .maxY)
            let ridge = roofConfiguration(.ridge, arms: arms, gableSide: gable)
            RoofConnector(ridge)
                .adding {
                    InsertedRoofStock(ridge, rafterLength: 0, beamLength: beamLength, includesBoxStock: false)
                        .inPart(stockPart)
                }
                .translated(y: y, z: ridgeZ)

            // Eaves: the +X one as built, the −X one turned 180° about Z, which swaps its beam arms
            for sx in [1.0, -1.0] {
                let flip = { (side: DirectionalAxis<D3>) in sx > 0 ? side : (side == .minY ? DirectionalAxis<D3>.maxY : .minY) }
                let localArms = arms.map(flip)
                // A gable stands on a corner shoe, an intermediate pair on saddles
                let support: EaveSupport = y == 0
                    ? .saddle(SaddleOptions())
                    : .cornerShoe(CornerShoeOptions(gableSide: flip(y < 0 ? .minY : .maxY)))
                let eave = roofConfiguration(.eave, arms: localArms, support: support, gableSide: gable.map(flip))
                RoofConnector(eave)
                    .adding {
                        InsertedRoofStock(eave, rafterLength: rafterLength, beamLength: beamLength, includesBoxStock: false)
                            .inPart(stockPart)
                    }
                    .rotated(z: sx > 0 ? 0° : 180°)
                    .translated(x: sx * stockX, y: y, z: eaveZ)
            }
        }
    }

    static func roofConfiguration(
        _ kind: RoofConnectorKind,
        arms: [DirectionalAxis<D3>],
        support: EaveSupport = .none,
        gableSide: DirectionalAxis<D3>? = nil
    ) -> RoofConnectorConfiguration {
        RoofConnectorConfiguration(
            kind: kind,
            socket: socket,
            socketDepth: depth,
            pitch: pitch,
            beamArms: arms,
            support: support,
            panels: RoofPanels(roofPanels: true, gableSide: gableSide, panelThickness: wallThickness),
            screw: PreviewDefaults.screw
        )
    }

    // MARK: - Roof panels and gable walls

    /// Layout of an intermediate eave connector, for the panel rules.
    static var eaveLayout: RoofLayout {
        RoofLayout(configuration: roofConfiguration(.eave, arms: [.minY, .maxY]), clearance: PreviewDefaults.clearance)
    }

    /// One roof panel per field between two rafter pairs on each roof side, in the rafter's plane
    /// from its end at the eave to its end at the ridge, and across between the rafter sockets.
    static var roofPanels: any Geometry3D {
        let eave = eaveLayout
        let rafter = eave.rafters[0]
        let start = eave.roofPanelEnd(for: rafter)
        let end = start + eave.roofPanelLength(boxWidth: width)
        let gap = PreviewDefaults.clearance / 2
        let fields: [ClosedRange<Double>] = [(-gableY + hub / 2 + gap)...(-hub / 2 - gap), (hub / 2 + gap)...(gableY - hub / 2 - gap)]

        // In the +X eave connector's frame: its rafter runs along −X before the rotation
        let side = Union {
            for field in fields {
                Box(x: end - start, y: field.upperBound - field.lowerBound, z: eave.roofPanelRange.upperBound - eave.roofPanelRange.lowerBound)
                    .translated(x: -end, y: field.lowerBound, z: eave.roofPanelRange.lowerBound)
            }
        }
        .rotated(y: pitch)
        .translated(x: stockX, z: eaveZ)

        return side.adding { side.rotated(z: 180°) }
    }

    /// The gable walls: pentagons in the gable slots, 2.5 inside the box ends, standing on the eave
    /// connectors' feet 2.5 above the top of the corners.
    static var gableWalls: any Geometry3D {
        let roof = eaveLayout
        let base = roof.gablePanelBase(boxWidth: width) / 2
        let edge = roof.gablePanelEdge
        let apex = roof.gablePanelHeight(boxWidth: width)
        let inset = PreviewDefaults.socketDimensions.wallThickness + PreviewDefaults.clearance / 2
        let wall = Polygon([
            Vector2D(-base, 0), Vector2D(base, 0), Vector2D(base, edge), Vector2D(0, apex), Vector2D(-base, edge),
        ])
        .extruded(height: wallThickness)
        .rotated(x: 90°)
        .translated(z: eaveZ - hub / 2 + roof.gableBaseLift)

        // Rotated about X, the wall spans y = −thickness … 0
        return wall.translated(y: -length / 2 + inset + wallThickness)
            .adding { wall.translated(y: length / 2 - inset) }
    }
}
