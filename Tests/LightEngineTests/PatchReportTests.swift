import XCTest
@testable import LightEngine

final class PatchReportTests: XCTestCase {
    private func show() -> Show {
        let spot = FixtureType(id: "aura", name: "Mac Aura", modes: [
            FixtureMode(id: "std", name: "Std", channels: [
                ChannelDef(attribute: "dimmer", kind: .intensity),
                ChannelDef(attribute: "pan", kind: .position),
                ChannelDef(attribute: "tilt", kind: .position),
            ]),
        ])
        let par = FixtureType(id: "par", name: "Par", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        var a = Fixture(id: "a", typeID: "aura", modeID: "std", universe: 2, address: 101)
        a.name = "Wash, left"
        var b = Fixture(id: "b", typeID: "par", modeID: "d", universe: 1, address: 1)
        b.name = "Par 1"
        var c = Fixture(id: "c", typeID: "aura", modeID: "std", universe: 2, address: 102)
        c.name = "Wash right"
        return Show(name: "Patch", fixtureTypes: [spot, par], fixtures: [a, b, c], cues: [], playbacks: [])
    }

    func testMatchingUsesTypeNameAndFilters() {
        let s = show()
        XCTAssertEqual(PatchReport.matching(s, query: "aura"), ["a", "c"])
        XCTAssertEqual(PatchReport.matching(s, query: "u:1"), ["b"])
        XCTAssertEqual(PatchReport.matching(s, query: "wash @102"), ["c"])
        XCTAssertEqual(PatchReport.matching(s, query: ""), ["a", "b", "c"])
    }

    func testUsageCountsOverlapsOnce() {
        XCTAssertEqual(PatchReport.usage(show()), [1: 1, 2: 4])
    }

    func testCSVIsSortedByAddressAndQuoted() {
        XCTAssertEqual(PatchReport.csv(show()), """
        Name,Type,Mode,Universe,Address,Footprint,DMX
        Par 1,Par,d,1,1,1,1.001
        "Wash, left",Mac Aura,std,2,101,3,2.101
        Wash right,Mac Aura,std,2,102,3,2.102

        """)
    }
}
