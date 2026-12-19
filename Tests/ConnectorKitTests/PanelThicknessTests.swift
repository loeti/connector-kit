import Testing
import Cadova
@testable import ConnectorKit

/// Panel thickness per panel (openspec/specs/panel-slots): 22 mm stock in a 27 socket, 0.2
/// clearance, wall 2.4, default panel 13.5.
struct PanelThicknessTests {
    let environment: @Sendable (inout EnvironmentValues) -> Void = { $0.tolerance = 0.2 }

    func layout(_ configuration: ConnectorConfiguration) -> ConnectorLayout {
        ConnectorLayout(configuration: configuration, clearance: 0.2)
    }

    func configuration(
        _ directions: [DirectionalAxis<D3>],
        panelSlots: PanelSlots,
        gussets: GussetStyle = .none,
        screwsPerArm: Int = 0
    ) -> ConnectorConfiguration {
        var configuration = referenceConfiguration(directions, gussets: gussets, screwsPerArm: screwsPerArm)
        configuration.panelSlots = panelSlots
        return configuration
    }

    /// The outer and inner wall of a slot, as ranges along the flush edge's axis.
    func walls(of slot: PanelSlot) -> (outer: ClosedRange<Double>, inner: ClosedRange<Double>) {
        let sign = slot.flushEdge.sign
        let edge = sign * slot.edgeDistance
        let innerEdge = edge - sign * (slot.wallThickness + slot.slotWidth)
        func range(_ a: Double, _ b: Double) -> ClosedRange<Double> { min(a, b)...max(a, b) }
        return (range(edge, edge - sign * slot.wallThickness), range(innerEdge, innerEdge - sign * slot.wallThickness))
    }

    func expect(_ range: ClosedRange<Double>, _ lower: Double, _ upper: Double, sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(abs(range.lowerBound - lower) < 1e-9 && abs(range.upperBound - upper) < 1e-9, "\(range) ≠ \(lower)…\(upper)", sourceLocation: sourceLocation)
    }

    let floor = ArmPair(.maxX, .maxY)
    let boxCornerPairs = [ArmPair(.maxX, .maxY), ArmPair(.maxX, .maxZ), ArmPair(.maxY, .maxZ)]

    @Test func `A thicker floor widens only its own slots`() throws {
        let slots = layout(configuration(
            [.maxX, .maxY, .maxZ],
            panelSlots: PanelSlots(betweenArms: boxCornerPairs, betweenArmsThicknesses: [floor: 18])
        )).panelSlots

        // Floor between +X and +Y: flush with −Z, 18.2 wide
        let floorSlot = try #require(slots.first { $0.face == .maxY && $0.flushEdge == .minZ })
        #expect(abs(floorSlot.slotWidth - 18.2) < 1e-9)
        expect(walls(of: floorSlot).outer, -13.5, -11.1)
        expect(walls(of: floorSlot).inner, 7.1, 9.5)

        // Wall between +X and +Z: flush with −Y, unchanged
        let wallSlot = try #require(slots.first { $0.face == .maxZ && $0.flushEdge == .minY })
        #expect(abs(wallSlot.slotWidth - 13.7) < 1e-9)
        expect(walls(of: wallSlot).outer, -13.5, -11.1)
        expect(walls(of: wallSlot).inner, 2.6, 5)
    }

    @Test func `A thinner wall on a box edge moves only its inner wall`() throws {
        let slots = layout(configuration(
            [.minX, .maxX],
            panelSlots: PanelSlots(faces: [.maxY, .maxZ], faceThicknesses: [.maxY: 10])
        )).panelSlots

        let side = try #require(slots.first { $0.face == .maxY })
        #expect(side.flushEdge == .minZ && abs(side.slotWidth - 10.2) < 1e-9)
        expect(walls(of: side).outer, -13.5, -11.1)
        expect(walls(of: side).inner, -0.9, 1.5)

        let top = try #require(slots.first { $0.face == .maxZ })
        #expect(top.flushEdge == .minY && abs(top.slotWidth - 13.7) < 1e-9)
        expect(walls(of: top).inner, 2.6, 5)
    }

    @Test func `An override sits next to a custom shared thickness`() {
        let slots = layout(configuration(
            [.maxX, .maxY, .maxZ],
            panelSlots: PanelSlots(betweenArms: boxCornerPairs, panelThickness: 10, betweenArmsThicknesses: [floor: 18])
        )).panelSlots
        #expect(slots.count == 6)
        // The floor's slots are on +Y of the +X arm and +X of the +Y arm, both flush with −Z
        let floorSlots = slots.filter { $0.flushEdge == .minZ }
        #expect(floorSlots.count == 2 && floorSlots.allSatisfy { abs($0.slotWidth - 18.2) < 1e-9 })
        #expect(slots.filter { $0.flushEdge != .minZ }.allSatisfy { abs($0.slotWidth - 10.2) < 1e-9 })
    }

    @Test func `An override is capped at the stock size`() {
        let capped = layout(configuration([.minX, .maxX], panelSlots: PanelSlots(faces: [.maxZ], faceThicknesses: [.maxZ: 30])))
        let atStock = layout(configuration([.minX, .maxX], panelSlots: PanelSlots(faces: [.maxZ], faceThicknesses: [.maxZ: 22])))
        #expect(capped.panelSlots.map(\.slotWidth) == atStock.panelSlots.map(\.slotWidth))
        let slot = capped.panelSlots[0]
        #expect(abs(2 * slot.wallThickness + slot.slotWidth - 27) < 1e-9)
    }

    @Test func `Overrides without a panel or equal to the shared thickness change nothing`() async throws {
        let plain = configuration([.minX, .maxX], panelSlots: PanelSlots(faces: [.maxZ]))
        let elsewhere = configuration([.minX, .maxX], panelSlots: PanelSlots(faces: [.maxZ], faceThicknesses: [.maxY: 10]))
        let same = configuration([.minX, .maxX], panelSlots: PanelSlots(faces: [.maxZ], faceThicknesses: [.maxZ: 13.5]))
        let (plainVolume, elsewhereVolume, sameVolume) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.measurements(of: Connector(plain)).volume,
                await evaluator.measurements(of: Connector(elsewhere)).volume,
                await evaluator.measurements(of: Connector(same)).volume
            )
        }
        #expect(abs(plainVolume - elsewhereVolume) < 0.01)
        #expect(abs(plainVolume - sameVolume) < 0.01)
    }

    @Test func `A screw is centered in a thinner slot`() {
        let extensionLayout = layout(configuration(
            [.minY, .maxY],
            panelSlots: PanelSlots(faces: [.maxZ], faceThicknesses: [.maxZ: 12]),
            screwsPerArm: 1
        ))
        for socket in extensionLayout.sockets {
            let top = socket.screwPlacements.filter { $0.side == .maxZ }
            // Slot 12.2 wider than the free part 27 − 4.8 − 12.2 = 10: 13.5 − 2.4 − 12.2 / 2 = 5.0
            #expect(top.count == 1 && top.allSatisfy { abs($0.offset - 5) < 1e-9 })
        }
    }

    @Test func `The reference panel of a thicker floor fills its slot`() async throws {
        let config = configuration(
            [.maxX, .maxY],
            panelSlots: PanelSlots(betweenArms: [floor], betweenArmsThicknesses: [floor: 18]),
            gussets: .quarterDisc(overhang: 8)
        )
        let panel = InsertedPanel(config, length: 50, height: 50)
        let (bounds, overlap) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.bounds(of: panel),
                await evaluator.measurements(of: panel.intersecting { Connector(config) }).volume
            )
        }
        let box = try #require(bounds)
        #expect(abs(box.minimum.x - 13.5) < 0.01 && abs(box.maximum.x - 63.5) < 0.01)
        #expect(abs(box.minimum.y - 13.5) < 0.01 && abs(box.maximum.y - 63.5) < 0.01)
        // 0.1 inside the outer wall at −11.1, then 18 further in
        #expect(abs(box.minimum.z - -11) < 0.01 && abs(box.maximum.z - 7) < 0.01)
        #expect(overlap < 0.001)
    }

    @Test func `The reference panel on a face uses its own thickness`() async throws {
        let config = configuration([.minY, .maxY], panelSlots: PanelSlots(faces: [.maxZ], faceThicknesses: [.maxZ: 10]))
        let panel = InsertedPanel(config, length: 50, height: 50)
        let (bounds, overlap) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.bounds(of: panel),
                await evaluator.measurements(of: panel.intersecting { Connector(config) }).volume
            )
        }
        let box = try #require(bounds)
        // From 11.0 inwards by 10
        #expect(abs(box.minimum.x - 1) < 0.01 && abs(box.maximum.x - 11) < 0.01)
        #expect(overlap < 0.001)
    }

    @Test(arguments: [GussetStyle.none, .quarterDisc(overhang: 8)])
    func `A box corner with a thick floor and thin walls stays one piece`(gussets: GussetStyle) async throws {
        let config = configuration(
            [.maxX, .maxY, .maxZ],
            panelSlots: PanelSlots(
                betweenArms: boxCornerPairs,
                panelThickness: 10,
                betweenArmsThicknesses: [floor: 18]
            ),
            gussets: gussets,
            screwsPerArm: 1
        )
        let panels = InsertedPanel(config, length: 50, height: 50)
        let (components, overlap) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.components(of: Connector(config)).count,
                await evaluator.measurements(of: panels.intersecting { Connector(config) }).volume
            )
        }
        #expect(components == 1)
        #expect(overlap < 0.001)
    }
}

/// Roof and gable panel thickness (openspec/specs/panel-slots): 22 mm stock in a 27 socket,
/// depth 25, 0.2 clearance, wall 2.4, default panel 13.5.
struct RoofPanelThicknessTests {
    let environment: @Sendable (inout EnvironmentValues) -> Void = { $0.tolerance = 0.2 }

    func configuration(
        _ kind: RoofConnectorKind,
        pitch: Angle = 30°,
        beamArms: [DirectionalAxis<D3>] = [.minY, .maxY],
        support: EaveSupport = .none,
        panels: RoofPanels,
        screw: SocketScrew? = nil
    ) -> RoofConnectorConfiguration {
        RoofConnectorConfiguration(
            kind: kind,
            socket: SocketSpec(stock: Stock(size: 22), wallRule: WallRule(.outerSize(27))),
            socketDepth: 25,
            pitch: pitch,
            beamArms: beamArms,
            support: support,
            panels: panels,
            screw: screw
        )
    }

    func layout(_ configuration: RoofConnectorConfiguration) -> RoofLayout {
        RoofLayout(configuration: configuration, clearance: 0.2)
    }

    /// Roof panels 10 thick and a gable panel 8 thick on −Y.
    let mixed = RoofPanels(roofPanels: true, gableSide: .minY, roofPanelThickness: 10, gablePanelThickness: 8)

    @Test func `A thinner gable panel narrows only the gable slots and moves the screw beside them`() throws {
        let ridge = layout(configuration(
            .ridge,
            panels: RoofPanels(roofPanels: true, gableSide: .minY, gablePanelThickness: 8),
            screw: .countersunk(.m3)
        ))
        for rafter in ridge.rafters {
            #expect(ridge.roofPanelSlots(for: rafter).allSatisfy { abs($0.slotWidth - 13.7) < 1e-9 })
            let gable = try #require(ridge.gableSlot(for: rafter))
            #expect(abs(gable.slotWidth - 8.2) < 1e-9)
        }
        // Free part 27 − 4.8 − 8.2 = 14 is wider than the slot: 2.4 + 8.2 / 2 = 6.5 towards +Y
        #expect(abs(ridge.rafterScrewOffset - 6.5) < 1e-9)
        #expect(abs(ridge.socket(for: ridge.rafters[0]).screwPlacements[0].offset - 6.5) < 1e-9)
    }

    @Test func `The foot of a thinner gable panel is as wide as its slot`() async throws {
        let foot = try #require(layout(configuration(.eave, panels: RoofPanels(gableSide: .minY, gablePanelThickness: 8))).gableFoot)
        let bounds = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            await evaluator.bounds(of: foot)
        }
        let box = try #require(bounds)
        // 2.4 + 8.2 + 2.4 = 13.0 from the gable edge
        #expect(abs(box.minimum.y - -13.5) < 0.01 && abs(box.maximum.y - -0.5) < 0.01)
    }

    @Test func `A roof panel override works like the same shared thickness`() {
        for kind in [RoofConnectorKind.eave, .ridge] {
            let overridden = layout(configuration(kind, panels: RoofPanels(roofPanels: true, roofPanelThickness: 10)))
            let shared = layout(configuration(kind, panels: RoofPanels(roofPanels: true, panelThickness: 10)))
            let plain = layout(configuration(kind, panels: RoofPanels(roofPanels: true)))
            let rafter = overridden.rafters[0]
            #expect(abs(overridden.roofSlotStart(for: rafter) - shared.roofSlotStart(for: rafter)) < 1e-9)
            #expect(abs(overridden.roofPanelEnd(for: rafter) - shared.roofPanelEnd(for: rafter)) < 1e-9)
            #expect(abs(overridden.roofPanelLength(boxWidth: 600) - shared.roofPanelLength(boxWidth: 600)) < 1e-9)
            // 13.5 − 2.4 − 0.1 = 11.0, then 10 further in
            #expect(abs(overridden.roofPanelRange.lowerBound - 1) < 1e-9 && abs(overridden.roofPanelRange.upperBound - 11) < 1e-9)
            // The default panel's strip reaches deeper, to −2.5, so the override does take effect
            #expect(abs(plain.roofPanelRange.lowerBound - -2.5) < 1e-9)
        }
    }

    @Test(arguments: [(RoofConnectorKind.ridge, 15.0), (.ridge, 30.0), (.ridge, 60.0), (.eave, 15.0), (.eave, 30.0), (.eave, 60.0)])
    func `Mixed panel slots stay out of the cavities and the connector is one piece`(kind: RoofConnectorKind, degrees: Double) async throws {
        let configuration = configuration(kind, pitch: Angle(degrees: degrees), panels: mixed)
        let layout = layout(configuration)
        let beamCavities: [any Geometry3D] = layout.beamSockets.map(\.negativeBody)
        var pairs: [(any Geometry3D, [any Geometry3D])] = []
        for rafter in layout.rafters {
            let own = layout.negativeBody(of: rafter)
            let all = beamCavities + layout.rafters.map { layout.negativeBody(of: $0) }
            for slot in layout.roofPanelSlots(for: rafter) {
                pairs.append((slot.rotated(y: rafter.rotation), all))
            }
            if let slot = layout.gableSlot(for: rafter) {
                pairs.append((slot.rotated(y: rafter.rotation), beamCavities + [own]))
            }
        }
        let checks = pairs
        let connector = RoofConnector(configuration)
        let panels = InsertedRoofPanels(configuration, length: 60, width: 40, height: 40)
        let stock = InsertedRoofStock(configuration, rafterLength: 60, beamLength: 60, includesBoxStock: false)
        let (intrusion, components, panelOverlap) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            var total = 0.0
            for (wall, cavities) in checks {
                total += await evaluator.measurements(of: wall.intersecting { Union { for cavity in cavities { cavity } } }).volume
            }
            let overlap = await evaluator.measurements(of: panels.intersecting { connector }).volume
                + evaluator.measurements(of: panels.intersecting { stock }).volume
            return (total, await evaluator.components(of: connector).count, overlap)
        }
        #expect(intrusion < 0.001)
        #expect(components == 1)
        #expect(panelOverlap < 0.001)
    }

    @Test func `The roof report states each panel's thickness`() {
        let ridge = layout(configuration(.ridge, panels: RoofPanels(roofPanels: true, gableSide: .minY, gablePanelThickness: 8)))
        let lines = RoofCutLengthReport(layout: ridge, boxWidth: 600).text.split(separator: "\n")
        let roofLine = lines.first { $0.hasPrefix("Roof panels:") }
        let gableLine = lines.first { $0.hasPrefix("Gable panel:") }
        #expect(roofLine?.contains("take panels 13.5 mm thick") == true)
        #expect(gableLine?.contains("take a panel 8 mm thick") == true)
    }
}
