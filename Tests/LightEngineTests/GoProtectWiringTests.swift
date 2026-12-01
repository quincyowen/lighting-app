import XCTest
@testable import LightEngine

final class GoProtectWiringTests: XCTestCase {
    private func engine() throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let show = Show(
            name: "Protect",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [
                Cue(id: "c1", name: "One", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.2)]]),
                Cue(id: "c2", name: "Two", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.5)]]),
                Cue(id: "c3", name: "Three", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.9)]]),
            ],
            playbacks: [
                Playback(id: "list", name: "List", priority: 5, cueIDs: ["c1", "c2", "c3"], moveInBlack: false),
                Playback(id: "other", name: "Other", priority: 4, cueIDs: ["c1", "c2"], moveInBlack: false),
            ],
            pages: [Page(id: 1, name: "Main", playbackIDs: ["list", "other"])]
        )
        return try Engine(show: show)
    }

    private func cue(_ e: Engine, _ id: String) -> Int? {
        e.stream.latest?.playbacks.first { $0.id == id }?.cueNumber
    }

    func testWindowIgnoresSecondGo() throws {
        let e = try engine()
        e.goProtectWindow = 1
        e.time = 0
        XCTAssertTrue(try e.protectedGo("list"))
        XCTAssertEqual(cue(e, "list"), 1)
        e.time = 0.5
        XCTAssertFalse(try e.protectedGo("list"))
        XCTAssertEqual(cue(e, "list"), 1)
        XCTAssertTrue(try e.protectedGo("other"))
        XCTAssertEqual(cue(e, "other"), 1)
        e.time = 1.0
        XCTAssertTrue(try e.protectedGo("list"))
        XCTAssertEqual(cue(e, "list"), 2)
    }

    func testOffAndUnknown() throws {
        let e = try engine()
        e.time = 3
        XCTAssertTrue(try e.protectedGo("list"))
        XCTAssertTrue(try e.protectedGo("list"))
        XCTAssertEqual(cue(e, "list"), 2)
        XCTAssertThrowsError(try e.protectedGo("nope"))
    }
}
