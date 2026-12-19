import Testing
import Cadova
@testable import ConnectorKit

/// Roof and gable panel slots on roof connectors for 22 mm stock in a 27 socket, depth 25, 0.2
/// clearance, with the default panel: 13.5 thick, slot 13.7 wide, 11 deep, walls 2.4.
struct RoofPanelTests {
    let environment: @Sendable (inout EnvironmentValues) -> Void = { $0.tolerance = 0.2 }

    func configuration(
        _ kind: RoofConnectorKind,
        pitch: Angle = 30°,
        beamArms: [DirectionalAxis<D3>] = [.minY, .maxY],
        support: EaveSupport = .none,
        panels: RoofPanels = RoofPanels(roofPanels: true),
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

    // MARK: - Rules

    @Test func `Roof slots and panels start clear of the beam socket at 30°`() {
        let eave = layout(configuration(.eave))
        let ridge = layout(configuration(.ridge))
        #expect(abs(eave.roofSlotStart(for: eave.rafters[0]) - 18.44) < 0.01)
        #expect(abs(eave.roofPanelEnd(for: eave.rafters[0]) - 18.54) < 0.01)
        for rafter in ridge.rafters {
            #expect(abs(ridge.roofSlotStart(for: rafter) - 18.44) < 0.01)
            #expect(abs(ridge.roofPanelEnd(for: rafter) - 17.13) < 0.01)
        }
    }

    @Test func `On a steep roof the slot starts past the stop`() {
        let eave = layout(configuration(.eave, pitch: 60°))
        let ridge = layout(configuration(.ridge, pitch: 60°))
        #expect(abs(eave.roofSlotStart(for: eave.rafters[0]) - 18.44) < 0.01)
        // The ridge stop 13.5 · tan 60° = 23.38 is farther out than the beam socket reaches
        #expect(abs(ridge.roofSlotStart(for: ridge.rafters[0]) - 23.38) < 0.01)
    }

    @Test func `Roof slots go on the faces towards a beam arm`() {
        let gable = layout(configuration(.ridge, beamArms: [.maxY]))
        for rafter in gable.rafters {
            #expect(gable.roofPanelSlots(for: rafter).map(\.face) == [.maxY])
        }
        let middle = layout(configuration(.eave))
        #expect(Set(middle.roofPanelSlots(for: middle.rafters[0]).map(\.face)) == [.minY, .maxY])
        let off = layout(configuration(.eave, panels: RoofPanels()))
        #expect(off.roofPanelSlots(for: off.rafters[0]).isEmpty)
    }

    @Test func `Roof slot is flush with the outer side`() throws {
        let eave = layout(configuration(.eave))
        let slot = try #require(eave.roofPanelSlots(for: eave.rafters[0]).first)
        #expect(slot.flushEdge == .maxZ)
        #expect(abs(slot.slotWidth - 13.7) < 1e-9 && abs(slot.wallHeight - 11) < 1e-9)
        // Eave rafter along −X in its own frame, from the slot start to the socket end at 38.5
        #expect(abs(slot.length.lowerBound - -38.5) < 1e-9 && abs(slot.length.upperBound - -18.44) < 0.01)
    }

    @Test func `Gable slots sit under the rafters on the gable side`() throws {
        let ridge = layout(configuration(.ridge, panels: RoofPanels(gableSide: .minY)))
        let slots = ridge.rafters.compactMap { ridge.gableSlot(for: $0) }
        #expect(slots.count == 2)
        for slot in slots {
            #expect(slot.face == .minZ && slot.flushEdge == .minY)
        }
        #expect(slots[0].length == 13.5...38.5)
        #expect(slots[1].length == -38.5...(-13.5))
    }

    @Test func `An eave connector on a corner shoe uses the shoe's gable side`() {
        let shoe = layout(configuration(.eave, support: .cornerShoe(CornerShoeOptions(gableSide: .maxY)), panels: RoofPanels(gableSide: .minY)))
        #expect(shoe.gableSide == .maxY)
        let none = layout(configuration(.eave, support: .cornerShoe(CornerShoeOptions(gableSide: .maxY)), panels: RoofPanels()))
        #expect(none.gableSide == nil)
    }

    @Test func `Rafter screws are centered in the gable slot`() {
        let ridge = layout(configuration(.ridge, panels: RoofPanels(gableSide: .minY), screw: .countersunk(.m3)))
        // 13.5 − 2.4 − 13.7 / 2 towards −Y
        #expect(abs(ridge.rafterScrewOffset - -4.25) < 1e-9)
        #expect(abs(ridge.socket(for: ridge.rafters[0]).screwPlacements[0].offset - -4.25) < 1e-9)
    }

    @Test func `Rafter screws go beside a thin gable panel's slot`() {
        let ridge = layout(configuration(.ridge, panels: RoofPanels(gableSide: .minY, gablePanelThickness: 4), screw: .countersunk(.m3)))
        // Free part 27 − 4.8 − 4.2 = 18 is wider than the 4.2 slot: 2.4 + 4.2 / 2 = 4.5 towards +Y
        #expect(abs(ridge.rafterScrewOffset - 4.5) < 1e-9)
        #expect(abs(ridge.socket(for: ridge.rafters[0]).screwPlacements[0].offset - 4.5) < 1e-9)
    }

    // MARK: - Geometry

    @Test func `Gable slot adds two walls and the foot to an eave connector`() async throws {
        // At 45° the walls stay above the hub's underside and clear of the foot
        let plain = RoofConnector(configuration(.eave, pitch: 45°, panels: RoofPanels()))
        let gable = RoofConnector(configuration(.eave, pitch: 45°, panels: RoofPanels(gableSide: .minY)))
        let (a, b) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (await evaluator.measurements(of: plain).volume, await evaluator.measurements(of: gable).volume)
        }
        // Walls 2 × 2.4 × 11 × 25, foot 25 × (2.4 + 13.7 + 2.4) × 2.4
        #expect(abs((b - a) - (2 * 2.4 * 11 * 25 + 25 * 18.5 * 2.4)) < 0.01)
    }

    @Test func `Gable slot walls stop at the hub's underside`() async throws {
        let gable = RoofConnector(configuration(.eave, panels: RoofPanels(gableSide: .minY)))
        let bounds = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            await evaluator.bounds(of: gable)
        }
        // At 30° the walls would reach to 13.5 · sin 30° − 24.5 · cos 30° = −14.5
        #expect(abs((try #require(bounds)).minimum.z - -13.5) < 0.01)
    }

    @Test func `Roof slot adds two walls from its start to the socket end`() async throws {
        let plain = RoofConnector(configuration(.eave, beamArms: [.maxY], panels: RoofPanels()))
        let slotted = RoofConnector(configuration(.eave, beamArms: [.maxY]))
        let start = layout(configuration(.eave)).roofSlotStart(for: layout(configuration(.eave)).rafters[0])
        let (a, b) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (await evaluator.measurements(of: plain).volume, await evaluator.measurements(of: slotted).volume)
        }
        #expect(abs((b - a) - 2 * 2.4 * 11 * (38.5 - start)) < 0.01)
    }

    @Test(arguments: [(RoofConnectorKind.ridge, 15.0), (.ridge, 30.0), (.ridge, 45.0), (.ridge, 60.0), (.eave, 15.0), (.eave, 30.0), (.eave, 45.0), (.eave, 60.0)])
    func `Slots stay out of the cavities and the connector is one piece`(kind: RoofConnectorKind, degrees: Double) async throws {
        let configuration = configuration(kind, pitch: Angle(degrees: degrees), panels: RoofPanels(roofPanels: true, gableSide: .minY))
        let layout = layout(configuration)
        let beamCavities: [any Geometry3D] = layout.beamSockets.map(\.negativeBody)
        // Roof slots against every cavity; a gable slot against the beams and its own rafter, because
        // on a steep ridge it reaches under the other rafter, whose cavity then wins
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
        let (intrusion, components) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            var total = 0.0
            for (wall, cavities) in checks {
                total += await evaluator.measurements(of: wall.intersecting { Union { for cavity in cavities { cavity } } }).volume
            }
            return (total, await evaluator.components(of: connector).count)
        }
        #expect(intrusion < 0.001)
        #expect(components == 1)
    }

    @Test(arguments: [(RoofConnectorKind.ridge, 30.0), (.ridge, 60.0), (.eave, 30.0), (.eave, 60.0)])
    func `Reference panels clear the connector and the stock`(kind: RoofConnectorKind, degrees: Double) async throws {
        let configuration = configuration(kind, pitch: Angle(degrees: degrees), panels: RoofPanels(roofPanels: true, gableSide: .minY))
        let connector = RoofConnector(configuration)
        let panels = InsertedRoofPanels(configuration, length: 60, width: 40, height: 40)
        let stock = InsertedRoofStock(configuration, rafterLength: 60, beamLength: 60, includesBoxStock: false)
        let (withConnector, withStock) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.measurements(of: panels.intersecting { connector }).volume,
                await evaluator.measurements(of: panels.intersecting { stock }).volume
            )
        }
        #expect(withConnector < 0.001)
        #expect(withStock < 0.001)
    }

    @Test(arguments: [30.0, 60.0])
    func `Full gable panel clears ridge, eaves and corner shoes`(degrees: Double) async throws {
        let width = 600.0
        let pitch = Angle(degrees: degrees)
        let gable = RoofPanels(gableSide: .minY)
        let ridgeConfiguration = configuration(.ridge, pitch: pitch, beamArms: [.maxY], panels: gable)
        let eaveConfiguration = configuration(.eave, pitch: pitch, beamArms: [.maxY], support: .cornerShoe(CornerShoeOptions(gableSide: .minY)), panels: gable)
        // The eave at −X is built with the gable on +Y and turned 180° about Z
        let otherEave = configuration(.eave, pitch: pitch, beamArms: [.minY], support: .cornerShoe(CornerShoeOptions(gableSide: .maxY)), panels: gable)
        let layout = layout(ridgeConfiguration)
        let eaveX = width / 2 - 13.5
        let ridgeZ = 13.5 + layout.ridgeHeight(boxWidth: width)

        // In the gable plane: the corners' top at z = 0, the eave hub centers 13.5 above it, the
        // panel's base on the feet 2.4 + 0.1 above it
        let lift = layout.gableBaseLift
        let base = layout.gablePanelBase(boxWidth: width) / 2
        let edge = lift + layout.gablePanelEdge
        let apex = lift + layout.gablePanelHeight(boxWidth: width)
        let outline = Polygon([
            Vector2D(-base, lift), Vector2D(base, lift), Vector2D(base, edge), Vector2D(0, apex), Vector2D(-base, edge)
        ])
        // Panel half the clearance inside the slot's outer wall: y = −13.5 + 2.4 + 0.1 … + 13.5
        let panel = outline
            .extruded(height: 13.5)
            .rotated(x: 90°)
            .translated(y: -11.0 + 13.5)
        let assembly = Union {
            RoofConnector(ridgeConfiguration).translated(z: ridgeZ)
            RoofConnector(eaveConfiguration).translated(x: eaveX, z: 13.5)
            RoofConnector(otherEave).rotated(z: 180°).translated(x: -eaveX, z: 13.5)
        }
        let (overlap, panelBounds) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (await evaluator.measurements(of: panel.intersecting { assembly }).volume, await evaluator.bounds(of: panel))
        }
        #expect(overlap < 0.01)
        let bounds = try #require(panelBounds)
        #expect(abs(bounds.minimum.y - -11.0) < 0.01 && abs(bounds.maximum.y - 2.5) < 0.01)
        #expect(abs(lift - 2.5) < 1e-9)
        // The apex stays below the ridge hub: 2.2 at 30°
        #expect((ridgeZ - 13.5) - apex > 0)
        if degrees == 30 {
            #expect(abs((ridgeZ - 13.5) - apex - 2.2) < 0.05)
        }
    }

    @Test func `Only an eave connector with a gable panel has a foot`() {
        #expect(layout(configuration(.eave, panels: RoofPanels(gableSide: .minY))).gableFoot != nil)
        #expect(layout(configuration(.eave)).gableFoot == nil)
        #expect(layout(configuration(.ridge, panels: RoofPanels(gableSide: .minY))).gableFoot == nil)
    }

    @Test func `Foot lies on the hub's underside plane under the gable slot`() async throws {
        let foot = try #require(layout(configuration(.eave, panels: RoofPanels(gableSide: .minY))).gableFoot)
        let bounds = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            await evaluator.bounds(of: foot)
        }
        let box = try #require(bounds)
        // x from the hub face 25 towards the rafter, y over the slot 2.4 + 13.7 + 2.4 from the gable
        // edge, 2.4 thick on z = −13.5
        #expect(abs(box.minimum.x - -38.5) < 0.01 && abs(box.maximum.x - -13.5) < 0.01)
        #expect(abs(box.minimum.y - -13.5) < 0.01 && abs(box.maximum.y - 5.0) < 0.01)
        #expect(abs(box.minimum.z - -13.5) < 0.01 && abs(box.maximum.z - -11.1) < 0.01)
    }

    @Test(arguments: [15.0, 30.0, 60.0])
    func `Gable eave connector stands on the corner without overlapping it`(degrees: Double) async throws {
        let roof = RoofConnector(configuration(
            .eave,
            pitch: Angle(degrees: degrees),
            beamArms: [.maxY],
            support: .cornerShoe(CornerShoeOptions(gableSide: .minY)),
            panels: RoofPanels(roofPanels: true, gableSide: .minY),
            screw: .countersunk(.m3)
        ))
        // Top corner of the box below: arms −X, +Y, −Z, its center a whole hub below the eave hub
        let corner = Connector(ConnectorConfiguration(
            socket: SocketSpec(stock: Stock(size: 22), wallRule: WallRule(.outerSize(27))),
            socketDepth: 25,
            arms: [Arm(.minX), Arm(.maxY), Arm(.minZ)],
            gussets: .quarterDisc(overhang: 8)
        )).translated(z: -27)
        let (overlap, components) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (await evaluator.measurements(of: roof.intersecting { corner }).volume, await evaluator.components(of: roof).count)
        }
        #expect(overlap < 0.001)
        #expect(components == 1)
    }

    // MARK: - Sizes

    @Test func `Panel sizes for a box 600 wide`() {
        let shallow = layout(configuration(.ridge))
        // 286.5 / cos 30° − 18.54 − 17.13
        #expect(abs(shallow.roofPanelLength(boxWidth: 600) - 295.15) < 0.01)
        #expect(abs(shallow.gablePanelBase(boxWidth: 600) - 545.8) < 1e-9)
        // On the feet, 2.5 above the corners' top: 5.65 − 2.5 and 163.21 − 2.5
        #expect(abs(shallow.gablePanelEdge - 3.15) < 0.01)
        #expect(abs(shallow.gablePanelHeight(boxWidth: 600) - 160.71) < 0.01)

        let steep = layout(configuration(.ridge, pitch: 45°))
        #expect(abs(steep.gablePanelEdge - 5.37) < 0.01)
        #expect(abs(steep.gablePanelHeight(boxWidth: 600) - 278.27) < 0.01)
    }
}
