import XCTest
@testable import LightEngine

final class PatchSlotsTests: XCTestCase {
    func testSlotsForShow() throws {
        let fixtureType = FixtureType(
            id: "par",
            name: "Par",
            modes: [
                FixtureMode(id: "m1", channels: [
                    ChannelDef(attribute: "dimmer", kind: .intensity),
                    ChannelDef(attribute: "pan", kind: .position),
                ])
            ]
        )
        
        let show = Show(
            name: "Test",
            fixtureTypes: [fixtureType],
            fixtures: [
                Fixture(id: "a", typeID: "par", modeID: "m1", universe: 1, address: 1),
                Fixture(id: "b", typeID: "par", modeID: "m1", universe: 2, address: 5),
            ],
            cues: [Cue(id: "test")],
            playbacks: [Playback(id: "test", priority: 10, cueIDs: ["test"])]
        )
        
        let slots = PatchMath.slots(for: show)
        
        XCTAssertEqual(slots.count, 2)
        XCTAssertEqual(slots[0].id, "a")
        XCTAssertEqual(slots[0].universe, 1)
        XCTAssertEqual(slots[0].address, 1)
        XCTAssertEqual(slots[0].channels, 2) // 2 channels from the mode
        
        XCTAssertEqual(slots[1].id, "b")
        XCTAssertEqual(slots[1].universe, 2)
        XCTAssertEqual(slots[1].address, 5)
        XCTAssertEqual(slots[1].channels, 2) // 2 channels from the mode
    }
}