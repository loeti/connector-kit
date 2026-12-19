import Testing
import Cadova
@testable import ConnectorKit

/// Shoes under box connectors (openspec/specs/connector-shoes), for the reference socket: 22 mm
/// stock, outer size 27, socket depth 25, clearance 0.2, so walls 2.4 thick and 0.1 off the faces.
struct ShoeTests {
    let environment: @Sendable (inout EnvironmentValues) -> Void = { $0.tolerance = 0.2 }

    func configuration(
        _ arms: [DirectionalAxis<D3>],
        walls: Set<DirectionalAxis<D3>>,
        depth: Double? = nil,
        gussets: GussetStyle = .quarterDisc(overhang: 8),
        panelSlots: PanelSlots = PanelSlots()
    ) -> ConnectorConfiguration {
        var configuration = referenceConfiguration(arms, gussets: gussets)
        configuration.panelSlots = panelSlots
        configuration.shoe = ShoeOptions(walls: walls, depth: depth)
        return configuration
    }

    func walls(_ configuration: ConnectorConfiguration) -> Set<DirectionalAxis<D3>> {
        ConnectorLayout(configuration: configuration, clearance: 0.2).shoeWalls
    }

    // MARK: - Where walls go

    @Test func `Box corner gets both outer walls`() {
        #expect(walls(configuration([.maxX, .maxY, .maxZ], walls: [.minX, .minY])) == [.minX, .minY])
    }

    @Test func `No wall on a face with an arm`() {
        #expect(walls(configuration([.maxX, .maxY, .maxZ], walls: [.minX, .maxX])) == [.minX])
    }

    @Test func `No wall on a face with a panel slot`() {
        let extensionWithSlot = configuration([.minX, .maxX], walls: [.minY, .maxY], panelSlots: PanelSlots(faces: [.maxY]))
        #expect(walls(extensionWithSlot) == [.minY])
    }

    @Test func `No shoe with an arm or a slot towards −Z`() {
        #expect(walls(configuration([.maxX, .maxY, .minZ], walls: [.minX, .minY])).isEmpty)
        #expect(walls(configuration([.minX, .maxX], walls: [.minY], panelSlots: PanelSlots(faces: [.minZ]))).isEmpty)
    }

    @Test func `Reducing sleeve gets no shoe`() {
        var sleeve = reducingSleeve
        sleeve.shoe = ShoeOptions(walls: [.minY])
        #expect(walls(sleeve).isEmpty)
        #expect(ConnectorLayout(configuration: sleeve, clearance: 0.2).shoe == nil)
    }

    // MARK: - Size and placement

    @Test func `Box corner shoe has the specified walls and collar`() async throws {
        let shoe = try #require(ConnectorLayout(configuration: boxCornerForStacking, clearance: 0.2).shoe)
        let (bounds, volume, pieces) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (await evaluator.bounds(of: shoe), await evaluator.measurements(of: shoe).volume, await evaluator.components(of: shoe).count)
        }
        let box = try #require(bounds)
        // Walls out to −16, each running to the +X/+Y socket end at 38.5
        #expect(abs(box.minimum.x - -16) < 0.01 && abs(box.minimum.y - -16) < 0.01)
        #expect(abs(box.maximum.x - 38.5) < 0.01 && abs(box.maximum.y - 38.5) < 0.01)
        // Down to −24.5, collar up to −13.5 + 4.8 = −8.7
        #expect(abs(box.minimum.z - -24.5) < 0.01 && abs(box.maximum.z - -8.7) < 0.01)
        // Two walls 2.4 × 54.5 × 11 and two collars 2.5 × 54.5 × 4.8, sharing their corner
        let walls = 2 * 2.4 * 54.5 * 11 - 2.4 * 2.4 * 11
        let collars = 2 * 2.5 * 54.5 * 4.8 - 2.5 * 2.5 * 4.8
        #expect(abs(volume - (walls + collars)) < 0.01, "Volume \(volume)")
        #expect(pieces == 1)
    }

    @Test func `Walls are 0.1 off the faces`() async throws {
        let shoe = try #require(ConnectorLayout(configuration: boxCornerForStacking, clearance: 0.2).shoe)
        let (gap, wall) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            // Slabs beside the −X face, below the bottom
            let gap = BoundingBox3D(minimum: [-13.6, -13.5, -24.5], maximum: [-13.5, 38.5, -13.5]).solid
            let wall = BoundingBox3D(minimum: [-16, -13.5, -24.5], maximum: [-13.6, 38.5, -13.5]).solid
            return (
                await evaluator.measurements(of: shoe.intersecting { gap }).volume,
                await evaluator.measurements(of: shoe.intersecting { wall }).volume
            )
        }
        #expect(gap < 0.001)
        #expect(abs(wall - 2.4 * 52 * 11) < 0.01)
    }

    @Test func `Edge connector shoe runs along the whole connector`() async throws {
        let shoe = try #require(ConnectorLayout(configuration: configuration([.minX, .maxX, .maxZ], walls: [.minY]), clearance: 0.2).shoe)
        let bounds = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            await evaluator.bounds(of: shoe)
        }
        let box = try #require(bounds)
        #expect(abs(box.minimum.x - -38.5) < 0.01 && abs(box.maximum.x - 38.5) < 0.01)
        #expect(abs(box.minimum.y - -16) < 0.01 && abs(box.maximum.y - -13.5) < 0.01)
        #expect(abs(box.minimum.z - -24.5) < 0.01)
    }

    @Test func `Custom depth`() async throws {
        let shoe = try #require(ConnectorLayout(configuration: configuration([.minX, .maxX, .maxZ], walls: [.minY], depth: 6), clearance: 0.2).shoe)
        let bounds = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            await evaluator.bounds(of: shoe)
        }
        #expect(abs(try #require(bounds).minimum.z - -19.5) < 0.01)
    }

    // MARK: - Stacking and printing

    @Test func `Box corner stands on the corner below without overlapping it`() async throws {
        let upper = Connector(boxCornerForStacking)
        let lower = Connector(referenceConfiguration([.maxX, .maxY, .minZ])).translated(z: -27)
        let (overlap, contact) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            let common = upper.intersecting { lower }
            return (await evaluator.measurements(of: common).volume, await evaluator.bounds(of: common))
        }
        #expect(overlap < 0.001, "Overlap \(overlap) mm³")
        // They touch only in the lower corner's top face, over its hub and arms
        let face = try #require(contact)
        #expect(abs(face.minimum.z - -13.5) < 0.01 && abs(face.maximum.z - -13.5) < 0.01)
        #expect(abs(face.minimum.x - -13.5) < 0.01 && abs(face.minimum.y - -13.5) < 0.01)
    }

    static let printableShoes: [(String, [DirectionalAxis<D3>], Set<DirectionalAxis<D3>>, [ArmPair])] = [
        ("Box corner", [.maxX, .maxY, .maxZ], [.minX, .minY], []),
        ("Box corner with panels", [.maxX, .maxY, .maxZ], [.minX, .minY], [ArmPair(.maxX, .maxY), ArmPair(.maxX, .maxZ), ArmPair(.maxY, .maxZ)]),
        ("Box edge", [.minX, .maxX, .maxZ], [.minY], []),
        ("Box edge with a panel", [.minX, .maxX, .maxZ], [.minY], [ArmPair(.maxX, .maxZ)]),
    ]

    @Test(arguments: printableShoes.map(\.0), [true, false])
    func `Connector with a shoe is one piece and takes its stock`(_ name: String, _ hasGussets: Bool) async throws {
        let (_, arms, shoeWalls, pairs) = try #require(Self.printableShoes.first { $0.0 == name })
        let configuration = configuration(
            arms,
            walls: shoeWalls,
            gussets: hasGussets ? .quarterDisc(overhang: 8) : .none,
            panelSlots: PanelSlots(betweenArms: pairs)
        )
        #expect(walls(configuration) == shoeWalls)
        let (pieces, overlap, panelOverlap) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            let connector = Connector(configuration)
            return (
                await evaluator.components(of: connector).count,
                await evaluator.measurements(of: connector.intersecting { InsertedStock(configuration, length: 60) }).volume,
                await evaluator.measurements(of: connector.intersecting { InsertedPanel(configuration, length: 60, height: 60) }).volume
            )
        }
        #expect(pieces == 1)
        #expect(overlap < 0.001, "Stock overlap \(overlap) mm³")
        #expect(panelOverlap < 0.001, "Panel overlap \(panelOverlap) mm³")
    }
}
