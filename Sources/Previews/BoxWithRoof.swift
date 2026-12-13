import Cadova
import ConnectorKit

/// A box of 600 × 800 × 400 over its outside, with walls on the bottom and the four sides, and a
/// removable gable roof at 30°: the gables stand on corner shoes on the box's top corners, flush with
/// the box ends, and one intermediate rafter pair in the middle sits on saddles. Stock and walls are reference geometry; every connector is printable.
///
/// Stock and wall sizes follow the cut-length rules, so the preview also checks that the parts
/// meet where the rules say they do.
enum BoxWithRoof {
    static let width = 600.0
    static let length = 800.0
    static let height = 400.0
    static let pitch: Angle = 30°
    static let wallThickness = 6.0

    @GeometryBuilder3D
    static var preview: any Geometry3D {
        let stockPart = Part("Stock", semantic: .context, color: Color(red: 0.80, green: 0.65, blue: 0.45))
        let wallPart = Part("Walls", semantic: .context, color: Color(red: 0.62, green: 0.78, blue: 0.88, alpha: 0.6))

        boxConnectors
            .adding {
                boxStock.inPart(stockPart)
                walls.inPart(wallPart)
                roofConnectors(stockPart: stockPart)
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

    /// Corner with its arms pointing into the box; it holds the bottom (bottom corners only) and
    /// the two side walls.
    static func corner(sx: Double, sy: Double, isTop: Bool) -> any Geometry3D {
        let x: DirectionalAxis<D3> = sx > 0 ? .minX : .maxX
        let y: DirectionalAxis<D3> = sy > 0 ? .minY : .maxY
        let z: DirectionalAxis<D3> = isTop ? .minZ : .maxZ
        var pairs = [ArmPair(x, z), ArmPair(y, z)]
        if !isTop { pairs.append(ArmPair(x, y)) }

        let configuration = ConnectorConfiguration(
            socket: socket,
            socketDepth: depth,
            arms: [Arm(x), Arm(y), Arm(z)],
            screw: PreviewDefaults.screw,
            gussets: .quarterDisc(overhang: 8),
            panelSlots: PanelSlots(betweenArms: pairs, panelThickness: wallThickness)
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

    /// Bottom and side walls, cut like the stock along their edges and resting in the corner slots,
    /// their outer face half the clearance inside the outer slot wall.
    static var walls: any Geometry3D {
        let dimensions = PreviewDefaults.socketDimensions
        let outer = dimensions.outerWidth / 2 - dimensions.wallThickness - dimensions.clearance / 2
        let alongX = stockX - hub / 2
        let alongY = stockY - hub / 2
        let z = (bottomZ + hub / 2)...(topZ - hub / 2)

        // Bottom
        var pieces: [any Geometry3D] = [
            box(x: -alongX...alongX, y: -alongY...alongY, z: span(from: bottomZ - outer, length: wallThickness, sign: 1))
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
            let ridge = roofConfiguration(.ridge, arms: arms)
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
                let eave = roofConfiguration(.eave, arms: localArms, support: support)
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

    static func roofConfiguration(_ kind: RoofConnectorKind, arms: [DirectionalAxis<D3>], support: EaveSupport = .none) -> RoofConnectorConfiguration {
        RoofConnectorConfiguration(
            kind: kind,
            socket: socket,
            socketDepth: depth,
            pitch: pitch,
            beamArms: arms,
            support: support,
            screw: PreviewDefaults.screw
        )
    }
}
