import Testing
import Cadova
@testable import ConnectorKit

/// Where screws go on a slotted face, and arms without screws, for the reference socket.
struct ScrewsBesideSlotTests {
    let environment: @Sendable (inout EnvironmentValues) -> Void = { $0.tolerance = 0.2 }

    /// Extension along Y with a slot on +Z, one M3 screw per arm.
    func extensionWithSlot(panelThickness: Double?) -> ConnectorConfiguration {
        var configuration = referenceConfiguration([.minY, .maxY])
        configuration.panelSlots = PanelSlots(faces: [.maxZ], panelThickness: panelThickness)
        return configuration
    }

    func topOffsets(_ configuration: ConnectorConfiguration) -> [Double] {
        ConnectorLayout(configuration: configuration, clearance: 0.2).sockets
            .flatMap(\.screwPlacements)
            .filter { $0.side == .maxZ }
            .map(\.offset)
    }

    @Test func `The default panel keeps the screw in the slot`() {
        // Slot 13.7, free part 27 − 4.8 − 13.7 = 8.5: in the slot at 4.25
        let offsets = topOffsets(extensionWithSlot(panelThickness: nil))
        #expect(offsets.count == 2 && offsets.allSatisfy { abs($0 - 4.25) < 1e-9 })
    }

    @Test func `A thin panel puts the screw beside its slot`() {
        // Slot 4.2, free part 27 − 4.8 − 4.2 = 18: centered on it at −(2.4 + 2.1) = −4.5
        let offsets = topOffsets(extensionWithSlot(panelThickness: 4))
        #expect(offsets.count == 2 && offsets.allSatisfy { abs($0 - -4.5) < 1e-9 })
    }

    @Test func `A screw on a face without a slot stays centered`() {
        var configuration = extensionWithSlot(panelThickness: 4)
        configuration.screwsPerArm = 2
        let bottom = ConnectorLayout(configuration: configuration, clearance: 0.2).sockets
            .flatMap(\.screwPlacements)
            .filter { $0.side == .minZ }
        #expect(bottom.count == 2 && bottom.allSatisfy { $0.offset == 0 })
    }

    @Test func `The screw beside a thin slot is open and leaves the slot walls whole`() async throws {
        let withScrews = extensionWithSlot(panelThickness: 4)
        let withoutScrews = {
            var configuration = withScrews
            configuration.screw = nil
            return configuration
        }()
        // The +Y socket's screw sits at y = 0.5 + 25 / 2 = 13, across at x = −4.5
        let probe = Cylinder(diameter: 2, height: 2.4).translated(x: -4.5, y: 13, z: 11.1)
        let (material, volumeWith, volumeWithout) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.measurements(of: Connector(withScrews).intersecting { probe }).volume,
                await evaluator.measurements(of: Connector(withScrews)).volume,
                await evaluator.measurements(of: Connector(withoutScrews)).volume
            )
        }
        #expect(material < 0.01)
        // Two holes through the socket wall only, none into a slot wall
        #expect(abs(volumeWithout - volumeWith - 2 * screwHoleVolume) < 0.05, "Removed \(volumeWithout - volumeWith)")
    }

    @Test func `An arm without screws has no screw hole`() async throws {
        let screwed = cornerWithThreeStocks
        let glued = {
            var configuration = screwed
            configuration.arms = [Arm(.maxX), Arm(.maxY), Arm(.maxZ, screws: [])]
            return configuration
        }()
        let layout = ConnectorLayout(configuration: glued, clearance: 0.2)
        #expect(layout.screwPlacements(for: glued.arms[2]).isEmpty)
        #expect(layout.screwPlacements(for: glued.arms[0]).count == 1)
        let (volumeScrewed, volumeGlued) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.measurements(of: Connector(screwed)).volume,
                await evaluator.measurements(of: Connector(glued)).volume
            )
        }
        #expect(abs(volumeGlued - volumeScrewed - screwHoleVolume) < 0.05, "Difference \(volumeGlued - volumeScrewed)")
    }
}
