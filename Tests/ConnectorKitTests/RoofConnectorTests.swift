import Testing
import Cadova
@testable import ConnectorKit

/// Roof connectors for 22 mm stock with an outer size of 27, socket depth 25 and 0.2 clearance.
struct RoofConnectorTests {
    let environment: @Sendable (inout EnvironmentValues) -> Void = { $0.tolerance = 0.2 }

    func configuration(
        _ kind: RoofConnectorKind,
        pitch: Angle = 30°,
        beamArms: [DirectionalAxis<D3>] = [.minY, .maxY],
        support: EaveSupport = .saddle(SaddleOptions()),
        screw: SocketScrew? = nil
    ) -> RoofConnectorConfiguration {
        RoofConnectorConfiguration(
            kind: kind,
            socket: SocketSpec(stock: Stock(size: 22), wallRule: WallRule(.outerSize(27))),
            socketDepth: 25,
            pitch: pitch,
            beamArms: beamArms,
            support: support,
            screw: screw
        )
    }

    func layout(_ configuration: RoofConnectorConfiguration) -> RoofLayout {
        RoofLayout(configuration: configuration, clearance: 0.2)
    }

    // MARK: - Rules

    @Test func `Pitch is limited to 15° … 60°`() {
        #expect(RoofConnectorConfiguration.pitchRange.contains(15°))
        #expect(RoofConnectorConfiguration.pitchRange.contains(60°))
        #expect(!RoofConnectorConfiguration.pitchRange.contains(70°))
        #expect(!RoofConnectorConfiguration.pitchRange.contains(10°))
    }

    @Test func `Rafters point along the pitch`() {
        let ridge = layout(configuration(.ridge)).rafters.map(\.vector)
        let eave = layout(configuration(.eave)).rafters.map(\.vector)
        let (c, s) = (cos(30°), sin(30°))

        #expect(ridge.count == 2)
        #expect((ridge[0] - Vector3D(c, 0, -s)).magnitude < 1e-9)
        #expect((ridge[1] - Vector3D(-c, 0, -s)).magnitude < 1e-9)
        #expect(eave.count == 1)
        #expect((eave[0] - Vector3D(-c, 0, s)).magnitude < 1e-9)
    }

    @Test func `Ridge stop distance grows with steep pitches`() {
        #expect(abs(layout(configuration(.ridge, pitch: 30°)).ridgeStopDistance - 13.5) < 1e-9)
        #expect(abs(layout(configuration(.ridge, pitch: 45°)).ridgeStopDistance - 13.5) < 1e-9)
        // 13.5 · tan 60° = 23.38
        #expect(abs(layout(configuration(.ridge, pitch: 60°)).ridgeStopDistance - 13.5 * 3.0.squareRoot()) < 1e-9)
        #expect(abs(layout(configuration(.eave, pitch: 60°)).stopDistance - 13.5) < 1e-9)
    }

    @Test func `Rafter sockets follow the box sizing rules`() {
        let layout = layout(configuration(.ridge))
        let socket = layout.socket(for: layout.rafters[0])
        #expect(abs(socket.dimensions.innerWidth - 22.2) < 1e-9)
        #expect(abs(socket.dimensions.wallThickness - 2.4) < 1e-9)
        #expect(abs(socket.start - 13.5) < 1e-9)
    }

    @Test func `Screws face the inside of the roof`() {
        let screw = SocketScrew.countersunk(.m3)
        let ridge = layout(configuration(.ridge, screw: screw))
        let eave = layout(configuration(.eave, screw: screw))

        #expect(ridge.beamSockets.allSatisfy { $0.screwPlacements.map(\.side) == [.minZ] })
        #expect(eave.beamSockets.allSatisfy { $0.screwPlacements.map(\.side) == [.minX] })
        #expect(eave.socket(for: eave.rafters[0]).screwPlacements.map(\.side) == [.minZ])
        #expect(ridge.rafters.allSatisfy { ridge.socket(for: $0).screwPlacements.map(\.side) == [.minZ] })
    }

    @Test func `Only an eave connector has a saddle`() {
        #expect(layout(configuration(.ridge)).saddle == nil)
        #expect(layout(configuration(.eave, support: .none)).saddle == nil)
        #expect(layout(configuration(.eave, support: .cornerShoe(CornerShoeOptions(gableSide: .minY)))).saddle == nil)
        #expect(layout(configuration(.eave)).saddle != nil)
    }

    @Test func `Saddle screw goes through the outer wall, halfway down`() throws {
        let layout = layout(configuration(.eave, support: .saddle(SaddleOptions(hasScrew: true)), screw: .countersunk(.m3)))
        let center = try #require(layout.saddleScrewCenter)
        // The channel's ceiling is 2.5 below the hub, then halfway down its 11 depth
        #expect((center - Vector3D(13.5, 0, -13.5 - 2.5 - 5.5)).magnitude < 1e-9)
        // Without screws there is no saddle screw either
        #expect(self.layout(configuration(.eave, support: .saddle(SaddleOptions(hasScrew: true)))).saddleScrewCenter == nil)
    }

    // MARK: - Geometry

    @Test func `Saddle hangs under the hub over the whole connector`() async throws {
        let saddle = try #require(layout(configuration(.eave)).saddle)
        let (bounds, volume, components) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (await evaluator.bounds(of: saddle), await evaluator.measurements(of: saddle).volume, await evaluator.components(of: saddle).count)
        }
        let box = try #require(bounds)
        #expect(abs(box.minimum.x - -13.5) < 0.01 && abs(box.maximum.x - 13.5) < 0.01)
        #expect(abs(box.minimum.y - -38.5) < 0.01 && abs(box.maximum.y - 38.5) < 0.01)
        // Ceiling 2.5 below the hub at −13.5, walls 11 further down
        #expect(abs(box.minimum.z - -27) < 0.01 && abs(box.maximum.z - -13.5) < 0.01)
        // Two walls of 2.4 × 13.5 × 77 and the spacer of 22.2 × 2.5 × 77
        #expect(abs(volume - (2 * 2.4 * 13.5 + 22.2 * 2.5) * 77) < 0.01)
        #expect(components == 1)
    }

    @Test func `Saddle puts the hub at the height of the box corners`() {
        // Saddle on the stock's top face (11 above its center), hub bottom 2.5 higher = corner top
        let layout = layout(configuration(.eave))
        #expect(abs(layout.saddleSpacer - 2.5) < 1e-9)
    }

    @Test func `Corner shoe holds the two outer faces of the corner`() async throws {
        let shoe = try #require(layout(configuration(.eave, beamArms: [.maxY], support: .cornerShoe(CornerShoeOptions(gableSide: .minY)))).cornerShoe)
        let (bounds, volume, components) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (await evaluator.bounds(of: shoe), await evaluator.measurements(of: shoe).volume, await evaluator.components(of: shoe).count)
        }
        let box = try #require(bounds)
        // Walls 0.1 outside the corner faces at 13.5, 2.4 thick: 13.6 … 16
        #expect(abs(box.maximum.x - 16) < 0.01 && abs(box.minimum.y - -16) < 0.01)
        // +X wall to the end of the eave beam socket, gable wall under the hub
        #expect(abs(box.maximum.y - 38.5) < 0.01 && abs(box.minimum.x - -13.5) < 0.01)
        // Walls down to −24.5, collar 2 × 2.4 above the corner's top at −13.5
        #expect(abs(box.minimum.z - -24.5) < 0.01 && abs(box.maximum.z - -8.7) < 0.01)
        // +X wall 2.4 × 54.5 × 11, gable wall 2.4 × 27.1 × 11 (to the inside of the +X wall),
        // collar from the corner's faces: (2.5 × 54.5 + 27 × 2.5) × 4.8
        #expect(abs(volume - ((2.4 * 54.5 + 2.4 * 27.1) * 11 + (2.5 * 54.5 + 27 * 2.5) * 4.8)) < 0.01)
        #expect(components == 1)
    }

    @Test func `Eave connector on a corner shoe is one piece`() async throws {
        let roof = RoofConnector(configuration(.eave, beamArms: [.maxY], support: .cornerShoe(CornerShoeOptions(gableSide: .minY)), screw: .countersunk(.m3)))
        let components = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            await evaluator.components(of: roof).count
        }
        #expect(components == 1)
    }

    @Test func `Corner shoe stands on the corner without overlapping it`() async throws {
        let roof = RoofConnector(configuration(.eave, beamArms: [.maxY], support: .cornerShoe(CornerShoeOptions(gableSide: .minY))))
        // Top corner of a box below: arms −X, +Y, −Z, its center a whole hub below the eave hub
        let corner = Connector(ConnectorConfiguration(
            socket: SocketSpec(stock: Stock(size: 22), wallRule: WallRule(.outerSize(27))),
            socketDepth: 25,
            arms: [Arm(.minX), Arm(.maxY), Arm(.minZ)],
            gussets: .quarterDisc(overhang: 8)
        )).translated(z: -27)
        let (overlap, contact) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            let common = roof.intersecting { corner }
            return (await evaluator.measurements(of: common).volume, await evaluator.bounds(of: common))
        }
        #expect(overlap < 0.001)
        // They touch only in the corner's top face, where the eave hub stands
        let face = try #require(contact)
        #expect(abs(face.minimum.z - -13.5) < 0.01 && abs(face.maximum.z - -13.5) < 0.01)
        #expect(abs(face.minimum.x - -13.5) < 0.01 && abs(face.maximum.x - 13.5) < 0.01)
    }

    @Test func `Ridge connector at 30° has the specified size`() async throws {
        let connector = RoofConnector(configuration(.ridge))
        let bounds = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            await evaluator.bounds(of: connector)
        }
        let box = try #require(bounds)
        let (c, s) = (cos(30°), sin(30°))
        // X ±(38.5 · cos 30° + 13.5 · sin 30°) = ±40.09, Z from −(38.5 · sin 30° + 13.5 · cos 30°) = −30.94 to 13.5
        #expect(abs(box.maximum.x - (38.5 * c + 13.5 * s)) < 0.01)
        #expect(abs(box.minimum.x + (38.5 * c + 13.5 * s)) < 0.01)
        #expect(abs(box.minimum.y - -38.5) < 0.01 && abs(box.maximum.y - 38.5) < 0.01)
        #expect(abs(box.minimum.z + (38.5 * s + 13.5 * c)) < 0.01)
        #expect(abs(box.maximum.z - 13.5) < 0.01)
    }

    @Test func `Eave connector at 30° has the specified size`() async throws {
        let connector = RoofConnector(configuration(.eave))
        let bounds = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            await evaluator.bounds(of: connector)
        }
        let box = try #require(bounds)
        let (c, s) = (cos(30°), sin(30°))
        #expect(abs(box.minimum.x + (38.5 * c + 13.5 * s)) < 0.01)
        #expect(abs(box.maximum.x - 13.5) < 0.01)
        #expect(abs(box.minimum.y - -38.5) < 0.01 && abs(box.maximum.y - 38.5) < 0.01)
        #expect(abs(box.minimum.z - -27) < 0.01)
        #expect(abs(box.maximum.z - (38.5 * s + 13.5 * c)) < 0.01)
    }

    @Test func `Saddle screw removes material from the saddle wall`() async throws {
        let plain = RoofConnector(configuration(.eave, support: .saddle(SaddleOptions(hasScrew: false)), screw: .countersunk(.m3)))
        let screwed = RoofConnector(configuration(.eave, support: .saddle(SaddleOptions(hasScrew: true)), screw: .countersunk(.m3)))
        let (a, b) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (await evaluator.measurements(of: plain).volume, await evaluator.measurements(of: screwed).volume)
        }
        #expect(a - b > 10)
    }

    @Test(arguments: [(RoofConnectorKind.ridge, 30.0), (.ridge, 45.0), (.ridge, 60.0), (.eave, 15.0), (.eave, 60.0)])
    func `Roof connector is one piece and takes its stock`(kind: RoofConnectorKind, degrees: Double) async throws {
        let configuration = configuration(kind, pitch: Angle(degrees: degrees), screw: .countersunk(.m3))
        let connector = RoofConnector(configuration)
        let stock = InsertedRoofStock(configuration, length: 50)
        let (components, overlap) = try await ModelFileGenerator.evaluate(environment: environment) { evaluator in
            (
                await evaluator.components(of: connector).count,
                await evaluator.measurements(of: connector.intersecting { stock }).volume
            )
        }
        #expect(components == 1)
        #expect(overlap < 0.001)
    }

    // MARK: - Cut lengths

    @Test func `Rafter cut length and ridge height for a box 600 wide`() {
        let shallow = layout(configuration(.ridge, pitch: 30°))
        // 286.5 / cos 30° − 13.5 − 13.5
        #expect(abs(shallow.rafterCutLength(boxWidth: 600) - 303.82) < 0.01)
        // 286.5 · tan 30°; the eave hubs stand on the corners, so the roof rises that plus one hub
        #expect(abs(shallow.ridgeHeight(boxWidth: 600) - 165.41) < 0.01)
        #expect(abs(shallow.roofHeight(boxWidth: 600) - 192.41) < 0.01)

        // 286.5 / cos 60° − 13.5 · tan 60° − 13.5
        let steep = layout(configuration(.ridge, pitch: 60°))
        #expect(abs(steep.rafterCutLength(boxWidth: 600) - 536.12) < 0.01)
    }

    @Test func `Beams lose one hub at each gable`() {
        let layout = layout(configuration(.ridge, beamArms: [.maxY]))
        #expect(abs(1000 - 2 * layout.hubSize - 946) < 1e-9)
    }
}
