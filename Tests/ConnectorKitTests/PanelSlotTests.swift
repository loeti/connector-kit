import Testing
import Cadova
@testable import ConnectorKit

struct PanelSlotTests {
    /// Slot on +Z of an extension along Y (2 × 25 + 1 = 51 long), flush with the +X edge,
    /// for 22 mm stock in a 27 socket: panel 13.5 + clearance 0.2, wall 2.4, depth 11.
    let slot = PanelSlot(
        face: .maxZ,
        flushEdge: .maxX,
        length: -25.5...25.5,
        faceDistance: 13.5,
        edgeDistance: 13.5,
        slotWidth: 13.7,
        wallThickness: 2.4,
        wallHeight: 11
    )

    @Test func `Panel slot stands on the face, flush with the edge`() async throws {
        let bounds = try await ModelFileGenerator.evaluate { evaluator in
            await evaluator.bounds(of: slot)
        }
        let box = try #require(bounds)

        // Across: outer wall 13.5 − 2.4 = 11.1 … 13.5, inner wall ends at 13.5 − (2.4 + 13.7 + 2.4) = −5
        #expect(abs(box.minimum.x - -5) < 0.01)
        #expect(abs(box.maximum.x - 13.5) < 0.01)
        // Along the stock: the whole extension
        #expect(abs(box.minimum.y - -25.5) < 0.01)
        #expect(abs(box.maximum.y - 25.5) < 0.01)
        // Out of the face: 13.5 … 13.5 + 11
        #expect(abs(box.minimum.z - 13.5) < 0.01)
        #expect(abs(box.maximum.z - 24.5) < 0.01)
    }

    @Test func `Panel slot has two walls with an open slot between them`() async throws {
        let (volume, componentCount) = try await ModelFileGenerator.evaluate { evaluator in
            (await evaluator.measurements(of: slot).volume, await evaluator.components(of: slot).count)
        }
        // Two walls of 2.4 × 11 × 51
        #expect(abs(volume - 2 * 2.4 * 11 * 51) < 0.01)
        #expect(componentCount == 2)
    }
}

struct PanelSlotRuleTests {
    func layout(
        _ directions: [DirectionalAxis<D3>],
        slots faces: [DirectionalAxis<D3>],
        panelThickness: Double? = nil,
        passThroughAxis: Axis3D? = nil,
        stockSize: Double = 22
    ) -> ConnectorLayout {
        var configuration = referenceConfiguration(directions, passThroughAxis: passThroughAxis)
        configuration.socket = SocketSpec(stock: Stock(size: stockSize), wallRule: WallRule(.outerSize(27)))
        configuration.panelSlots = PanelSlots(faces: faces, panelThickness: panelThickness)
        return ConnectorLayout(configuration: configuration, clearance: 0.2)
    }

    @Test func `An extension carries a slot along its whole length, flush with the positive edge`() throws {
        let slots = layout([.minY, .maxY], slots: [.maxZ]).panelSlots
        let slot = try #require(slots.first)
        #expect(slots.count == 1)
        #expect(slot.face == .maxZ)
        #expect(slot.flushEdge == .maxX)
        #expect(slot.length == -25.5...25.5)
        // Panel 13.5 (half of 27) + clearance 0.2; depth 11 (half of 22); wall as the socket's
        #expect(abs(slot.slotWidth - 13.7) < 1e-9)
        #expect(slot.wallHeight == 11)
        #expect(abs(slot.wallThickness - 2.4) < 1e-9)
        #expect(slot.faceDistance == 13.5)
        #expect(slot.edgeDistance == 13.5)
    }

    @Test func `An adapter carries a slot from the stop lip to its socket end`() throws {
        let slot = try #require(layout([.maxX], slots: [.maxZ]).panelSlots.first)
        #expect(slot.flushEdge == .maxY)
        #expect(slot.length == -0.5...25.5)
    }

    @Test func `A slot on −Y of an extension along X is flush with +Z`() throws {
        let slot = try #require(layout([.minX, .maxX], slots: [.minY]).panelSlots.first)
        #expect(slot.flushEdge == .maxZ)
    }

    @Test func `Slots are ignored where they don't apply`() {
        // Corner, tee and reducing sleeve have no straight stock axis
        #expect(layout([.maxX, .maxY, .maxZ], slots: [.maxZ]).panelSlots.isEmpty)
        #expect(layout([.minX, .maxX, .minY], slots: [.maxZ]).panelSlots.isEmpty)
        #expect(layout([], slots: [.maxZ], passThroughAxis: .x).panelSlots.isEmpty)
        // An end face of an extension along X
        #expect(layout([.minX, .maxX], slots: [.maxX, .minX]).panelSlots.isEmpty)
    }

    func edges(_ faces: [DirectionalAxis<D3>]) -> [DirectionalAxis<D3>: DirectionalAxis<D3>] {
        Dictionary(uniqueKeysWithValues: layout([.minX, .maxX], slots: faces).panelSlots.map { ($0.face, $0.flushEdge) })
    }

    @Test func `Two neighbouring slots form a box corner with the stock inside`() {
        #expect(edges([.maxY, .maxZ]) == [.maxY: .minZ, .maxZ: .minY])
        #expect(edges([.minY, .minZ]) == [.minY: .maxZ, .minZ: .maxY])
        #expect(edges([.maxY, .minZ]) == [.maxY: .maxZ, .minZ: .minY])
    }

    @Test func `Opposite slots line up as one wall`() {
        #expect(edges([.maxZ, .minZ]) == [.maxZ: .maxY, .minZ: .maxY])
    }

    @Test func `A slot between two neighbours uses the positive edge`() {
        #expect(edges([.maxY, .maxZ, .minY]) == [.maxZ: .maxY, .maxY: .minZ, .minY: .minZ])
    }

    @Test func `Screws on a slotted face are centered in the slot`() {
        var configuration = referenceConfiguration([.minY, .maxY], screwsPerArm: 2)
        configuration.panelSlots = PanelSlots(faces: [.maxZ])
        let layout = ConnectorLayout(configuration: configuration, clearance: 0.2)
        for socket in layout.sockets {
            // Slot flush with +X: its center is 13.5 − 2.4 − 13.7 / 2 = 4.25 from the axis
            let top = socket.screwPlacements.filter { $0.side == .maxZ }
            let bottom = socket.screwPlacements.filter { $0.side == .minZ }
            #expect(top.count == 1 && bottom.count == 1)
            #expect(top.allSatisfy { abs($0.offset - 4.25) < 1e-9 })
            #expect(bottom.allSatisfy { $0.offset == 0 })
        }
    }

    @Test func `Each face carries at most one slot`() {
        #expect(layout([.minX, .maxX], slots: [.maxZ, .maxZ, .minY]).panelSlots.map(\.face) == [.maxZ, .minY])
    }

    @Test func `The panel is at most as thick as the stock`() {
        let capped = layout([.minX, .maxX], slots: [.maxZ], panelThickness: 30)
        #expect(capped.panelThickness == 22)
        // 2.4 + 22.2 + 2.4 = 27: the slot fills the whole face
        let slot = capped.panelSlots[0]
        #expect(abs(2 * slot.wallThickness + slot.slotWidth - 27) < 1e-9)
    }

    @Test func `Slot walls follow the socket wall, also at its minimum`() throws {
        // 25 mm stock in a 27 socket: the wall would be 0.9, so the minimum of 1.2 applies
        let slot = try #require(layout([.minX, .maxX], slots: [.maxZ], stockSize: 25).panelSlots.first)
        #expect(abs(slot.wallThickness - 1.2) < 1e-9)
    }
}

struct PanelSlotGeometryTests {
    let environment: @Sendable (inout EnvironmentValues) -> Void = { $0.tolerance = 0.2 }

    func configuration(_ directions: [DirectionalAxis<D3>], slots faces: [DirectionalAxis<D3>]) -> ConnectorConfiguration {
        var configuration = referenceConfiguration(directions, screwsPerArm: 0)
        configuration.panelSlots = PanelSlots(faces: faces)
        return configuration
    }

    @Test func `An extension with a slot on top grows by the slot`() async throws {
        let withSlot = configuration([.minY, .maxY], slots: [.maxZ])
        let without = configuration([.minY, .maxY], slots: [])
        let (bounds, volumeWith, volumeWithout) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.bounds(of: Connector(withSlot)),
                await evaluator.measurements(of: Connector(withSlot)).volume,
                await evaluator.measurements(of: Connector(without)).volume
            )
        }
        let size = try #require(bounds?.size)
        // 27 wide, 2 × 25 + 1 long, 27 + 11 tall
        #expect(abs(size.x - 27) < 0.01)
        #expect(abs(size.y - 51) < 0.01)
        #expect(abs(size.z - 38) < 0.01)
        // Two walls of 2.4 × 11 × 51
        #expect(abs((volumeWith - volumeWithout) - 2 * 2.4 * 11 * 51) < 0.01)
    }

    @Test func `Four widest slots stay one piece without overlapping`() async throws {
        var widest = configuration([.minX, .maxX], slots: [.maxY, .minY, .maxZ, .minZ])
        widest.panelSlots.panelThickness = 22
        let withSlots = widest
        let without = configuration([.minX, .maxX], slots: [])
        let (volumeWith, volumeWithout, componentCount) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.measurements(of: Connector(withSlots)).volume,
                await evaluator.measurements(of: Connector(without)).volume,
                await evaluator.components(of: Connector(withSlots)).count
            )
        }
        // Four slots of two walls 2.4 × 11 × 51 each; any overlap would make it smaller
        #expect(abs((volumeWith - volumeWithout) - 4 * 2 * 2.4 * 11 * 51) < 0.01)
        #expect(componentCount == 1)
    }

    @Test func `The panel sits in the slot of an extension without touching the connector`() async throws {
        let extensionWithSlot = configuration([.minY, .maxY], slots: [.maxZ])
        let (bounds, overlap) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            let panel = InsertedPanel(extensionWithSlot, length: 50, height: 50)
            return (
                await evaluator.bounds(of: panel),
                await evaluator.measurements(of: panel.intersecting { Connector(extensionWithSlot) }).volume
            )
        }
        let box = try #require(bounds)
        // Across: 0.1 inside the outer wall at 11.1, then 13.5 further in
        #expect(abs(box.minimum.x - -2.5) < 0.01)
        #expect(abs(box.maximum.x - 11) < 0.01)
        // Along: 50 beyond the stop lip (0.5) on both sides
        #expect(abs(box.minimum.y - -50.5) < 0.01)
        #expect(abs(box.maximum.y - 50.5) < 0.01)
        // Out of the face: 13.5 … 13.5 + 50
        #expect(abs(box.minimum.z - 13.5) < 0.01)
        #expect(abs(box.maximum.z - 63.5) < 0.01)
        // It rests on the face, but doesn't overlap
        #expect(overlap < 0.001)
    }

    @Test func `The panel of an adapter ends at the stop lip`() async throws {
        let adapter = configuration([.maxX], slots: [.maxZ])
        let bounds = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            await evaluator.bounds(of: InsertedPanel(adapter, length: 50, height: 50))
        }
        let box = try #require(bounds)
        #expect(abs(box.minimum.x - -0.5) < 0.01)
        #expect(abs(box.maximum.x - 50.5) < 0.01)
    }

    @Test func `The screw hole in a slot is open at the slot's center`() async throws {
        var withScrews = referenceConfiguration([.minY, .maxY])
        withScrews.panelSlots = PanelSlots(faces: [.maxZ])
        let connector = Connector(withScrews)
        // A probe through the top wall where the hole should be: the +Y socket's screw sits at
        // y = 0.5 + 25 / 2 = 13, and across at the slot's center x = 4.25
        let probe = Cylinder(diameter: 2, height: 2.4).translated(x: 4.25, y: 13, z: 11.1)
        let material = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            await evaluator.measurements(of: connector.intersecting { probe }).volume
        }
        #expect(material < 0.01)
    }

    @Test func `A corner ignores the slot`() async throws {
        let (volumeWith, volumeWithout) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.measurements(of: Connector(configuration([.maxX, .maxY, .maxZ], slots: [.maxZ]))).volume,
                await evaluator.measurements(of: Connector(configuration([.maxX, .maxY, .maxZ], slots: []))).volume
            )
        }
        #expect(abs(volumeWith - volumeWithout) < 0.01)
    }
}

struct CornerPanelTests {
    let environment: @Sendable (inout EnvironmentValues) -> Void = { $0.tolerance = 0.2 }

    func configuration(
        _ directions: [DirectionalAxis<D3>],
        panels: [ArmPair],
        gussets: GussetStyle = .quarterDisc(overhang: 8)
    ) -> ConnectorConfiguration {
        var configuration = referenceConfiguration(directions, gussets: gussets, screwsPerArm: 0)
        configuration.panelSlots = PanelSlots(betweenArms: panels)
        return configuration
    }

    func layout(_ directions: [DirectionalAxis<D3>], panels: [ArmPair]) -> ConnectorLayout {
        ConnectorLayout(configuration: configuration(directions, panels: panels), clearance: 0.2)
    }

    @Test func `A corner panel puts a slot on each arm, flush with the bottom`() {
        let slots = layout([.maxX, .maxY], panels: [ArmPair(.maxX, .maxY)]).panelSlots
        #expect(slots.count == 2)
        let onX = try? #require(slots.first { $0.face == .maxY })
        let onY = try? #require(slots.first { $0.face == .maxX })
        #expect(onX?.length == 13.5...38.5)
        #expect(onY?.length == 13.5...38.5)
        #expect(onX?.flushEdge == .minZ && onY?.flushEdge == .minZ)
        #expect(onX.map { abs($0.wallHeight - 11) < 1e-9 } == true)
    }

    @Test func `A corner panel with an arm below sits flush with the top`() {
        let slots = layout([.maxX, .maxY, .minZ], panels: [ArmPair(.maxX, .maxY)]).panelSlots
        #expect(slots.count == 2 && slots.allSatisfy { $0.flushEdge == .maxZ })
    }

    @Test func `With arms in both directions across, the corner panel sits on the − side`() {
        let slots = layout([.maxX, .maxY, .maxZ, .minZ], panels: [ArmPair(.maxX, .maxY)]).panelSlots
        #expect(slots.count == 2 && slots.allSatisfy { $0.flushEdge == .minZ && $0.drawsOuterWall })
        let all = layout([.minX, .maxX, .minY, .maxY, .minZ, .maxZ], panels: [ArmPair(.maxX, .maxY), ArmPair(.minY, .maxZ)])
        #expect(all.panelSlots.count == 4)
        #expect(all.gussets.isEmpty)
        #expect(Set(all.panelSlots.map(\.flushEdge)) == [.minZ, .minX])
    }

    @Test func `No corner panel without both arms`() {
        #expect(layout([.maxX, .maxY], panels: [ArmPair(.maxX, .maxZ)]).panelSlots.isEmpty)
    }

    func screwSides(_ directions: [DirectionalAxis<D3>], panels: [ArmPair] = [], gussets: GussetStyle = .quarterDisc(overhang: 8), screwsPerArm: Int = 1) -> [DirectionalAxis<D3>: [DirectionalAxis<D3>]] {
        var config = configuration(directions, panels: panels, gussets: gussets)
        config.screwsPerArm = screwsPerArm
        let layout = ConnectorLayout(configuration: config, clearance: 0.2)
        return Dictionary(uniqueKeysWithValues: config.arms.map { ($0.direction, layout.screwPlacements(for: $0).map(\.side)) })
    }

    @Test func `Screws stay off the gusset side`() {
        // The gusset of +X/+Y sits on top because of the arm −Z
        let sides = screwSides([.maxX, .maxY, .minZ])
        #expect(sides[.maxX] == [.maxY])
        #expect(sides[.maxY] == [.maxX])
        // Without gussets the top is free again
        #expect(screwSides([.maxX, .maxY, .minZ], gussets: .none)[.maxX] == [.maxZ])
    }

    @Test func `Screws stay off the side of a corner panel`() {
        // No gussets, but the panel between +X and +Y sits on the − side under the arm +Z
        let sides = screwSides([.maxX, .maxY, .minZ, .maxZ], panels: [ArmPair(.maxX, .maxY)], gussets: .none, screwsPerArm: 2)
        #expect(sides[.maxX] == [.maxZ, .maxZ])
    }

    @Test func `A second screw doesn't go on an outer side`() {
        // Default corner: the arm +X has its gusset of +X/+Y on −Z, opposite its top screw
        let sides = screwSides([.maxX, .maxY, .maxZ], screwsPerArm: 2)
        #expect(sides[.maxX] == [.maxZ, .maxZ])
        // An extension has no outer sides, so the second screw goes opposite
        #expect(screwSides([.minX, .maxX], screwsPerArm: 2)[.maxX] == [.maxZ, .minZ])
    }

    @Test func `A tee can hold two panels`() {
        let slots = layout([.minX, .maxX, .maxY], panels: [ArmPair(.minX, .maxY), ArmPair(.maxX, .maxY)]).panelSlots
        #expect(slots.count == 4)
        #expect(slots.filter { $0.face == .maxY }.count == 2)
        #expect(Set(slots.filter { $0.face != .maxY }.map(\.face)) == [.minX, .maxX])
    }

    @Test func `A pair with a panel keeps its gusset`() {
        let corner = layout([.maxX, .maxY], panels: [ArmPair(.maxX, .maxY)])
        #expect(corner.gussets.count == 1)
        #expect(corner.panelSlots.allSatisfy { !$0.drawsOuterWall })
        let tee = layout([.minX, .maxX, .maxY], panels: [ArmPair(.maxX, .maxY)])
        #expect(tee.gussets.count == 2)
        #expect(tee.panelSlots.count == 2 && tee.panelSlots.allSatisfy { !$0.drawsOuterWall })
        #expect(ArmPair(.maxY, .maxX) == ArmPair(.maxX, .maxY))
    }

    @Test func `A corner with a panel adds the L-shaped slot to the bare corner`() async throws {
        let withPanel = configuration([.maxX, .maxY], panels: [ArmPair(.maxX, .maxY)], gussets: .none)
        let bare = configuration([.maxX, .maxY], panels: [], gussets: .none)
        let (bounds, volumeWith, volumeBare, components) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.bounds(of: Connector(withPanel)),
                await evaluator.measurements(of: Connector(withPanel)).volume,
                await evaluator.measurements(of: Connector(bare)).volume,
                await evaluator.components(of: Connector(withPanel)).count
            )
        }
        let box = try #require(bounds)
        #expect(abs(box.size.x - 52) < 0.01 && abs(box.size.y - 52) < 0.01 && abs(box.size.z - 27) < 0.01)
        // Two slots of two walls 2.4 × 11 × 25, overlapping in the 11 × 11 corner
        #expect(abs((volumeWith - volumeBare) - (2 * (2 * 2.4 * 11 * 25) - 2 * 2.4 * 11 * 11)) < 0.01)
        #expect(components == 1)
    }

    @Test func `The corner panel rests on the socket faces and the gusset without overlap`() async throws {
        let config = configuration([.maxX, .maxY], panels: [ArmPair(.maxX, .maxY)])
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
        #expect(abs(box.minimum.z - -11) < 0.01 && abs(box.maximum.z - 2.5) < 0.01)
        #expect(overlap < 0.001)
    }

    @Test func `Gusset and slots join into one piece`() async throws {
        let config = configuration([.maxX, .maxY], panels: [ArmPair(.maxX, .maxY)])
        let layout = ConnectorLayout(configuration: config, clearance: 0.2)
        let gusset = try #require(layout.gussets.first)
        let slots = layout.panelSlots
        let connector = Connector(config)
        let (bounds, components, gussetVolume, gussetInside, slotVolumes, slotsInside) =
            try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
                var slotVolumes: [Double] = []
                var slotsInside: [Double] = []
                for slot in slots {
                    slotVolumes.append(await evaluator.measurements(of: slot).volume)
                    slotsInside.append(await evaluator.measurements(of: connector.intersecting { slot }).volume)
                }
                return (
                    await evaluator.bounds(of: connector),
                    await evaluator.components(of: connector).count,
                    await evaluator.measurements(of: gusset).volume,
                    await evaluator.measurements(of: connector.intersecting { gusset }).volume,
                    slotVolumes,
                    slotsInside
                )
            }
        let box = try #require(bounds)
        #expect(abs(box.size.x - 52) < 0.01 && abs(box.size.y - 52) < 0.01 && abs(box.size.z - 27) < 0.01)
        #expect(components == 1)
        // Flush with the bottom, as thick as the slot walls
        let gussetBox = try await ModelFileGenerator.evaluate(environment: environment) { await $0.bounds(of: gusset) }
        #expect(abs((gussetBox?.minimum.z ?? 0) - -13.5) < 0.01 && abs((gussetBox?.maximum.z ?? 0) - -11.1) < 0.01)
        // Nothing of the gusset or the slots is lost in the union
        #expect(abs(gussetInside - gussetVolume) < 0.01)
        for (inside, whole) in zip(slotsInside, slotVolumes) {
            #expect(abs(inside - whole) < 0.01)
        }
    }

    @Test func `Without gussets the slots keep their outer walls`() {
        let corner = ConnectorLayout(
            configuration: configuration([.maxX, .maxY], panels: [ArmPair(.maxX, .maxY)], gussets: .none),
            clearance: 0.2
        )
        #expect(corner.panelSlots.count == 2 && corner.panelSlots.allSatisfy(\.drawsOuterWall))
    }

    @Test func `The gusset replaces the outer walls`() async throws {
        let withPanel = configuration([.maxX, .maxY], panels: [ArmPair(.maxX, .maxY)])
        let gussetsOnly = configuration([.maxX, .maxY], panels: [])
        let (volumeWith, volumeWithout) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.measurements(of: Connector(withPanel)).volume,
                await evaluator.measurements(of: Connector(gussetsOnly)).volume
            )
        }
        // Only the inner walls: 2.4 × 11 × 25 on each arm, overlapping in the 11 × 11 corner
        #expect(abs((volumeWith - volumeWithout) - (2 * (2.4 * 11 * 25) - 2.4 * 11 * 11)) < 0.01)
    }
}
