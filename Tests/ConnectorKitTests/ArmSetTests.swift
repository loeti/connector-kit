import Testing
import Cadova
@testable import ConnectorKit

struct ArmSetTests {
    @Test func `A straight connector has one axis`() {
        #expect(ArmSet([Arm(.minY), Arm(.maxY)]).straightAxis == .y)
        #expect(ArmSet([Arm(.maxX)]).straightAxis == .x)
        #expect(ArmSet([Arm(.maxX), Arm(.maxY)]).straightAxis == nil)
        #expect(ArmSet([]).straightAxis == nil)
    }

    @Test func `Arms in both directions need one arm on each side`() {
        let tee = ArmSet([Arm(.minX), Arm(.maxX), Arm(.minY)])
        #expect(tee.hasArms(inBothDirectionsAlong: .x))
        #expect(tee.hasArms(inBothDirectionsAlong: .y) == false)
        #expect(tee.hasArms(inBothDirectionsAlong: .z) == false)
    }

    @Test func `Each pair of perpendicular arms appears once`() {
        let tee = ArmSet([Arm(.minX), Arm(.maxX), Arm(.minY)])
        let pairs = tee.perpendicularPairs.map { [$0.0, $0.1] }
        #expect(pairs == [[.minX, .minY], [.maxX, .minY]])
    }
}

struct ExtentTests {
    func layout(_ configuration: ConnectorConfiguration) -> ConnectorLayout {
        ConnectorLayout(configuration: configuration, clearance: 0.2)
    }

    @Test func `An extension reaches a socket depth beyond the stop lip on both sides`() {
        // 25 + 0.5 on each side
        #expect(layout(extensionOfTwoStocks).extent(along: .y) == -25.5...25.5)
        // Across the axis only the socket's outer size
        #expect(layout(extensionOfTwoStocks).extent(along: .x) == -13.5...13.5)
    }

    @Test func `A single arm reaches out on its side only`() {
        #expect(layout(referenceConfiguration([.maxX])).extent(along: .x) == -0.5...25.5)
    }

    @Test func `A corner reaches beyond the hub towards its arms`() {
        // Hub 27, socket 25: 13.5 + 25 = 38.5 towards +X, the hub face on the other side
        #expect(layout(cornerWithThreeStocks).extent(along: .x) == -13.5...38.5)
    }

    @Test func `Pass-through leaves no stop lip`() {
        #expect(layout(referenceConfiguration([.minX, .maxX], passThroughAxis: .x)).extent(along: .x) == -25...25)
    }
}
