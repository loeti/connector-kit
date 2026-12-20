import Testing
import Cadova
@testable import ConnectorKit

/// Eave connectors joined to a box's top corner, for 22 mm stock in a 27 socket, depth 25, 0.2
/// clearance, M3 screws and the default panel: 13.5 thick, slot 13.7 wide, 11 deep, walls 2.4.
struct EaveBoxCornerTests {
    let environment: @Sendable (inout EnvironmentValues) -> Void = { $0.tolerance = 0.2 }
    let socket = SocketSpec(stock: Stock(size: 22), wallRule: WallRule(.outerSize(27)))

    func configuration(
        pitch: Angle = 30°,
        gableSide: DirectionalAxis<D3> = .minY,
        gableEndStock: Bool = true,
        eaveStock: Bool = true,
        gussets: GussetStyle = .quarterDisc(overhang: 8),
        boxPanels: [ArmPair] = [],
        panels: RoofPanels = RoofPanels(),
        screw: SocketScrew? = .countersunk(.m3)
    ) -> RoofConnectorConfiguration {
        RoofConnectorConfiguration(
            kind: .eave,
            socket: socket,
            socketDepth: 25,
            pitch: pitch,
            beamArms: [gableSide.opposite],
            support: .boxCorner(BoxCornerOptions(
                gableSide: gableSide,
                hasGableEndStock: gableEndStock,
                hasEaveStock: eaveStock,
                gussets: gussets,
                panelSlots: PanelSlots(betweenArms: boxPanels)
            )),
            panels: panels,
            screw: screw
        )
    }

    func layout(_ configuration: RoofConnectorConfiguration) -> RoofLayout {
        RoofLayout(configuration: configuration, clearance: 0.2)
    }

    func screwSides(_ layout: RoofLayout) throws -> [DirectionalAxis<D3>: [DirectionalAxis<D3>]] {
        let box = try #require(layout.boxCornerLayout)
        return Dictionary(uniqueKeysWithValues: box.sockets.map { ($0.direction, $0.screwPlacements.map(\.side)) })
    }

    // MARK: - Full hub

    @Test func `A connector that keeps its hub has no stop lip with one arm`() {
        var configuration = ConnectorConfiguration(socket: socket, socketDepth: 25, arms: [Arm(.minZ)])
        let plain = ConnectorLayout(configuration: configuration, clearance: 0.2)
        #expect(abs(plain.sockets[0].start - 0.5) < 1e-9)

        configuration.keepsHub = true
        let kept = ConnectorLayout(configuration: configuration, clearance: 0.2)
        #expect(kept.hub?.size == Vector3D(27, 27, 27))
        #expect(abs(kept.sockets[0].start - 13.5) < 1e-9)
        #expect(kept.hubOpenings.isEmpty)
        #expect(kept.extent(along: .z) == -38.5...13.5)
    }

    // MARK: - Box part

    @Test func `Box part hangs directly under the eave hub`() throws {
        let layout = layout(configuration())
        let box = try #require(layout.boxCornerLayout)
        #expect(layout.boxCornerOffset == Vector3D(0, 0, -27))
        #expect(box.hub?.size == Vector3D(27, 27, 27))
    }

    @Test func `Arms of the box part follow the gable side and the stock switches`() throws {
        let both = try #require(layout(configuration()).boxCornerConfiguration)
        #expect(both.arms.map(\.direction) == [.minZ, .minX, .maxY])
        let plusY = try #require(layout(configuration(gableSide: .maxY, eaveStock: false)).boxCornerConfiguration)
        #expect(plusY.arms.map(\.direction) == [.minZ, .minX])
        let post = try #require(layout(configuration(gableEndStock: false, eaveStock: false)).boxCornerLayout)
        #expect(post.sockets.map(\.direction) == [.minZ])
        #expect(abs(post.sockets[0].start - 13.5) < 1e-9)
        #expect(layout(configuration()).boxCornerConfiguration?.keepsHub == true)
    }

    @Test func `No other support has a box part`() {
        let shoe = RoofConnectorConfiguration(
            kind: .eave, socket: socket, socketDepth: 25, pitch: 30°,
            support: .cornerShoe(CornerShoeOptions(gableSide: .minY))
        )
        #expect(layout(shoe).boxCornerConfiguration == nil)
        var ridge = configuration()
        ridge.kind = .ridge
        #expect(layout(ridge).boxCornerConfiguration == nil)
    }

    @Test func `Eave box corner measures 53.6 × 52 × 96.4`() async throws {
        let roof = RoofConnector(configuration())
        let bounds = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            await evaluator.bounds(of: roof)
        }
        let box = try #require(bounds)
        #expect(abs(box.minimum.x - -40.09) < 0.01 && abs(box.maximum.x - 13.5) < 0.01)
        #expect(abs(box.minimum.y - -13.5) < 0.01 && abs(box.maximum.y - 38.5) < 0.01)
        #expect(abs(box.minimum.z - -65.5) < 0.01 && abs(box.maximum.z - 30.94) < 0.01)
    }

    // MARK: - Screws

    @Test func `Box part screws stay off the box's outside`() throws {
        let both = try screwSides(layout(configuration()))
        #expect(both[.minX] == [.maxY] && both[.maxY] == [.minX] && both[.minZ] == [.maxY])

        // Without the stock along the eave, the −X arm's top would come first
        let gableEnd = try screwSides(layout(configuration(eaveStock: false)))
        #expect(gableEnd[.minX] == [.maxY] && gableEnd[.minZ] == [.maxY])

        // Without gussets no arm has an outer side of its own; the gable side still defines the
        // outside: +X, −Y and the top stay free
        let bare = try screwSides(layout(configuration(gussets: .none)))
        #expect(bare[.minX] == [.maxY] && bare[.maxY] == [.minX] && bare[.minZ] == [.maxY])
        let bareMirrored = try screwSides(layout(configuration(gableSide: .maxY, gussets: .none)))
        #expect(bareMirrored[.minX] == [.minY] && bareMirrored[.minY] == [.minX] && bareMirrored[.minZ] == [.minY])

        // Gable +Y without the stock along the eave: the −X arm's screw goes inside, on −Y
        let gablePlusY = try screwSides(layout(configuration(gableSide: .maxY, eaveStock: false)))
        #expect(gablePlusY[.minX] == [.minY] && gablePlusY[.minZ] == [.minY])

        // Without the stock along the gable end: the eave arm's screw goes inside, on −X
        let eaveOnly = try screwSides(layout(configuration(gableEndStock: false)))
        #expect(eaveOnly[.maxY] == [.minX] && eaveOnly[.minZ] == [.maxY])

        let mirrored = try screwSides(layout(configuration(gableSide: .maxY)))
        #expect(mirrored[.minX] == [.minY] && mirrored[.minY] == [.minX] && mirrored[.minZ] == [.minY])
    }

    // MARK: - Gussets and panels

    @Test func `Gussets sit on the box part's outer sides`() async throws {
        let layout = layout(configuration())
        let box = try #require(layout.boxCornerLayout)
        let sides = Dictionary(uniqueKeysWithValues: box.gussets.map { (ArmPair($0.first, $0.second), box.cornerSide(for: ArmPair($0.first, $0.second))) })
        #expect(sides == [ArmPair(.minX, .minZ): .minY, ArmPair(.maxY, .minZ): .maxX, ArmPair(.minX, .maxY): .maxZ])

        let top = try #require(box.gussets.first { ArmPair($0.first, $0.second) == ArmPair(.minX, .maxY) })
        let offset = layout.boxCornerOffset
        let bounds = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            await evaluator.bounds(of: top.translated(offset))
        }
        let gusset = try #require(bounds)
        #expect(abs(gusset.minimum.z - -15.9) < 0.01 && abs(gusset.maximum.z - -13.5) < 0.01)
    }

    @Test func `The gable side defines the outside whichever arms there are`() throws {
        // Gable +Y without the stock along the eave: by the arms alone, Y would have its outer side
        // on −Y, inside the box
        let plusY = try #require(layout(configuration(gableSide: .maxY, eaveStock: false, boxPanels: [ArmPair(.minX, .minZ)])).boxCornerLayout)
        #expect(plusY.gussets.map { plusY.cornerSide(for: ArmPair($0.first, $0.second)) } == [.maxY])
        #expect(plusY.cornerSide(for: ArmPair(.minX, .minZ)) == .maxY)

        // Without the stock along the gable end: by the arms alone, X would have its outer side on
        // −X, inside the box
        let eaveOnly = try #require(layout(configuration(gableEndStock: false, boxPanels: [ArmPair(.maxY, .minZ)])).boxCornerLayout)
        #expect(eaveOnly.gussets.map { eaveOnly.cornerSide(for: ArmPair($0.first, $0.second)) } == [.maxX])
        #expect(eaveOnly.cornerPanelSlots.allSatisfy { $0.flushEdge == .maxX })
    }

    @Test func `Box end wall on the +Y gable lies in the plane of the gable wall`() async throws {
        let configuration = configuration(gableSide: .maxY, eaveStock: false, boxPanels: [ArmPair(.minX, .minZ)], panels: RoofPanels(gableSide: .maxY))
        let layout = layout(configuration)
        let endWall = try #require(layout.boxCornerLayout?.cornerPanelPieces(length: 50).first)
        let gable = try #require(layout.panelPieces(for: layout.rafters[0], length: 50, width: 50, height: 40).last)
        let offset = layout.boxCornerOffset
        let (wallBounds, gableBounds) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (await evaluator.bounds(of: endWall.translated(offset)), await evaluator.bounds(of: gable))
        }
        let wall = try #require(wallBounds)
        let gablePanel = try #require(gableBounds)
        #expect(abs(wall.minimum.y - -2.5) < 0.01 && abs(wall.maximum.y - 11.0) < 0.01)
        #expect(abs(gablePanel.minimum.y - -2.5) < 0.01 && abs(gablePanel.maximum.y - 11.0) < 0.01)
    }

    @Test func `Box end wall lies in the plane of the gable wall`() async throws {
        let configuration = configuration(boxPanels: [ArmPair(.minX, .minZ)], panels: RoofPanels(gableSide: .minY))
        let layout = layout(configuration)
        let endWall = try #require(layout.boxCornerLayout?.cornerPanelPieces(length: 50).first)
        let gable = try #require(layout.panelPieces(for: layout.rafters[0], length: 50, width: 50, height: 40).last)
        let offset = layout.boxCornerOffset
        let (wallBounds, gableBounds) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (await evaluator.bounds(of: endWall.translated(offset)), await evaluator.bounds(of: gable))
        }
        let wall = try #require(wallBounds)
        let gablePanel = try #require(gableBounds)
        #expect(abs(wall.minimum.y - -11.0) < 0.01 && abs(wall.maximum.y - 2.5) < 0.01)
        #expect(abs(gablePanel.minimum.y - -11.0) < 0.01 && abs(gablePanel.maximum.y - 2.5) < 0.01)
    }

    // MARK: - Gable foot and post slot

    @Test func `Gable foot stays with the stock along the gable end`() {
        let withStock = layout(configuration(panels: RoofPanels(gableSide: .minY)))
        #expect(withStock.gableFoot != nil)
        #expect(withStock.postGableSlot == nil)
    }

    @Test func `Without the stock along the gable end the gable wall continues down the post`() async throws {
        let configuration = configuration(gableEndStock: false, panels: RoofPanels(gableSide: .minY))
        let layout = layout(configuration)
        #expect(layout.gableFoot == nil)
        let slot = try #require(layout.postGableSlot)
        let roof = RoofConnector(configuration)
        let walls = BoundingBox3D(minimum: Vector3D(-24.5, -13.5, -65.5), maximum: Vector3D(-13.5, 5.0, -13.5)).solid
        let opening = BoundingBox3D(minimum: Vector3D(-24.5, -11.1, -65.5), maximum: Vector3D(-13.5, 2.6, -13.5)).solid
        let (bounds, wallVolume, openingVolume) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.bounds(of: slot),
                await evaluator.measurements(of: roof.intersecting { walls }).volume,
                await evaluator.measurements(of: roof.intersecting { opening }).volume
            )
        }
        let box = try #require(bounds)
        #expect(abs(box.minimum.x - -24.5) < 0.01 && abs(box.maximum.x - -13.5) < 0.01)
        #expect(abs(box.minimum.y - -13.5) < 0.01 && abs(box.maximum.y - 5.0) < 0.01)
        #expect(abs(box.minimum.z - -65.5) < 0.01 && abs(box.maximum.z - -13.5) < 0.01)
        // Two walls 2.4 × 11 × 52, nothing in the opening
        #expect(abs(wallVolume - 2 * 2.4 * 11 * 52) < 0.01)
        #expect(openingVolume < 0.001)
    }

    @Test func `No post slot without a gable panel`() {
        #expect(layout(configuration(gableEndStock: false)).postGableSlot == nil)
    }

    // MARK: - Side wall up to the eave beam

    @Test func `Without the stock along the eave the side wall reaches up to the eave beam`() async throws {
        let wall = configuration(eaveStock: false, boxPanels: [ArmPair(.maxY, .minZ)])
        let plain = configuration(eaveStock: false)
        let layout = layout(wall)
        #expect(layout.eaveWallPair == ArmPair(.maxY, .minZ))
        #expect(layout.eaveWallSlots.map(\.face) == [.maxY, .minZ])
        #expect(layout.eaveWallSlots.allSatisfy { $0.flushEdge == .maxX })

        let (withWall, without) = (RoofConnector(wall), RoofConnector(plain))
        let opening = BoundingBox3D(minimum: Vector3D(-2.6, 13.5, -65.5), maximum: Vector3D(11.1, 38.5, -13.5)).solid
        let (a, b, openingVolume, bounds) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.measurements(of: withWall).volume,
                await evaluator.measurements(of: without).volume,
                await evaluator.measurements(of: withWall.intersecting { opening }).volume,
                await evaluator.bounds(of: Union { for slot in layout.eaveWallSlots { slot } })
            )
        }
        // Post slot walls 2 × 2.4 × 11 × 52, beam slot walls 2 × 2.4 × 11 × 25, sharing 2 × 2.4 × 11 × 11
        #expect(abs((a - b) - 2 * 2.4 * 11 * (52 + 25 - 11)) < 0.01)
        #expect(openingVolume < 0.001)
        let box = try #require(bounds)
        #expect(abs(box.minimum.x - -5.0) < 0.01 && abs(box.maximum.x - 13.5) < 0.01)
        #expect(abs(box.minimum.y - 13.5) < 0.01 && abs(box.maximum.y - 38.5) < 0.01)
        #expect(abs(box.minimum.z - -65.5) < 0.01 && abs(box.maximum.z - -13.5) < 0.01)
    }

    @Test func `With the stock along the eave the pair is a regular panel between arms`() {
        let layout = layout(configuration(boxPanels: [ArmPair(.maxY, .minZ)]))
        #expect(layout.eaveWallPair == nil && layout.eaveWallSlots.isEmpty)
        #expect(layout.boxCornerLayout?.cornerPanelPairs == [ArmPair(.maxY, .minZ)])
    }

    @Test func `Post screw goes in the side wall's slot`() throws {
        let layout = layout(configuration(eaveStock: false, boxPanels: [ArmPair(.maxY, .minZ)]))
        let post = try #require(layout.boxCornerLayout?.sockets.first { $0.direction == .minZ })
        // Slot 13.7 is wider than the free 8.5: centered in it, 13.5 − 2.4 − 6.85 = 4.25 towards +X
        #expect(post.screwPlacements.map(\.side) == [.maxY])
        #expect(abs(post.screwPlacements[0].offset - 4.25) < 1e-9)
    }

    // MARK: - One piece

    struct Variant: Sendable, CustomTestStringConvertible {
        let gableSide: DirectionalAxis<D3>
        let gableEndStock: Bool
        let eaveStock: Bool
        let gussets: Bool
        let gable: Bool

        var testDescription: String {
            "gable \(gableSide.sign < 0 ? "−Y" : "+Y"), X stock \(gableEndStock), Y stock \(eaveStock), gussets \(gussets), gable panel \(gable)"
        }
    }

    static let variants: [Variant] = {
        var variants: [Variant] = []
        for gableEndStock in [true, false] {
            for eaveStock in [true, false] {
                for gussets in [true, false] {
                    for gable in [true, false] {
                        variants.append(Variant(gableSide: .minY, gableEndStock: gableEndStock, eaveStock: eaveStock, gussets: gussets, gable: gable))
                    }
                }
            }
        }
        variants.append(Variant(gableSide: .maxY, gableEndStock: true, eaveStock: true, gussets: true, gable: true))
        variants.append(Variant(gableSide: .maxY, gableEndStock: false, eaveStock: true, gussets: true, gable: true))
        return variants
    }()

    @Test(arguments: variants)
    func `Eave box corner is one piece and takes its stock and panels`(_ variant: Variant) async throws {
        let configuration = configuration(
            gableSide: variant.gableSide,
            gableEndStock: variant.gableEndStock,
            eaveStock: variant.eaveStock,
            gussets: variant.gussets ? .quarterDisc(overhang: 8) : .none,
            boxPanels: ArmSet(BoxCornerOptions(gableSide: variant.gableSide, hasGableEndStock: variant.gableEndStock, hasEaveStock: variant.eaveStock).armDirections.map { Arm($0) }).panelPairs
                + (variant.eaveStock ? [] : [ArmPair(variant.gableSide.opposite, .minZ)]),
            panels: RoofPanels(roofPanels: true, gableSide: variant.gable ? variant.gableSide : nil)
        )
        let roof = RoofConnector(configuration)
        let stock = InsertedRoofStock(configuration, length: 50)
        let panels = InsertedRoofPanels(configuration, length: 50, width: 50, height: 50)
        let (components, stockOverlap, panelOverlap) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.components(of: roof).count,
                await evaluator.measurements(of: roof.intersecting { stock }).volume,
                await evaluator.measurements(of: roof.intersecting { panels }).volume
            )
        }
        #expect(components == 1)
        #expect(stockOverlap < 0.001)
        #expect(panelOverlap < 0.001)
    }

    // MARK: - Cut lengths

    @Test func `Box part stock is cut like a box corner's`() throws {
        let box = try #require(layout(configuration()).boxCornerLayout)
        for arm in box.configuration.arms {
            #expect(box.cutDeduction(for: arm, measuredTo: .outerFace) == 27)
        }
    }

    @Test func `Gable wall continued as the box end wall for a box 600 × 500`() {
        let layout = layout(configuration(gableEndStock: false, panels: RoofPanels(gableSide: .minY)))
        #expect(layout.continuesGableWall)
        #expect(abs(layout.gableWallExtension(boxHeight: 500) - 475.5) < 1e-9)
        #expect(abs(layout.gablePanelBase(boxWidth: 600) - 545.8) < 1e-9)
        #expect(abs(layout.gablePanelHeight(boxWidth: 600) + layout.gableWallExtension(boxHeight: 500) - 636.21) < 0.01)
        #expect(abs(layout.gablePanelEdge + layout.gableWallExtension(boxHeight: 500) - 478.65) < 0.01)
        #expect(!self.layout(configuration(panels: RoofPanels(gableSide: .minY))).continuesGableWall)
    }
}

/// The roof report for an eave connector on a box corner.
struct EaveBoxCornerReportTests {
    func layout(gableEndStock: Bool, gable: Bool) -> RoofLayout {
        RoofLayout(configuration: RoofConnectorConfiguration(
            kind: .eave,
            socket: SocketSpec(stock: Stock(size: 22), wallRule: WallRule(.outerSize(27))),
            socketDepth: 25,
            pitch: 30°,
            beamArms: [.maxY],
            support: .boxCorner(BoxCornerOptions(gableSide: .minY, hasGableEndStock: gableEndStock)),
            panels: RoofPanels(gableSide: gable ? .minY : nil)
        ), clearance: 0.2)
    }

    @Test func `Report states the continued gable wall for a box 600 × 500`() {
        let lines = RoofCutLengthReport(layout: layout(gableEndStock: false, gable: true), boxWidth: 600, boxHeight: 500).text.split(separator: "\n")
        let wall = lines.first { $0.hasPrefix("Gable and end wall:") }
        #expect(wall?.contains("545.8 mm across its base and 636.2 mm high, with vertical edges of 478.6 mm") == true)
        #expect(!lines.contains { $0.hasPrefix("Gable panel:") })
        #expect(lines.contains { $0.hasPrefix("Box corner:") && $0.contains("27 mm shorter") })
    }

    @Test func `Report states the side wall up to the eave beam`() {
        let layout = RoofLayout(configuration: RoofConnectorConfiguration(
            kind: .eave,
            socket: SocketSpec(stock: Stock(size: 22), wallRule: WallRule(.outerSize(27))),
            socketDepth: 25,
            pitch: 30°,
            beamArms: [.maxY],
            support: .boxCorner(BoxCornerOptions(gableSide: .minY, hasEaveStock: false, panelSlots: PanelSlots(betweenArms: [ArmPair(.maxY, .minZ)])))
        ), clearance: 0.2)
        let lines = RoofCutLengthReport(layout: layout, boxWidth: 600).text.split(separator: "\n")
        #expect(lines.contains { $0.hasPrefix("Side wall:") && $0.contains("less 27 mm") && $0.contains("13.5 mm thick") })
    }

    @Test func `With the gable end stock the gable panel is reported as usual`() {
        let lines = RoofCutLengthReport(layout: layout(gableEndStock: true, gable: true), boxWidth: 600, boxHeight: 500).text.split(separator: "\n")
        #expect(lines.contains { $0.hasPrefix("Gable panel:") && $0.contains("545.8") && $0.contains("160.7") })
        #expect(!lines.contains { $0.hasPrefix("Gable and end wall:") })
    }
}
