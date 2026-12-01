import XCTest
@testable import LightEngine

final class EngineBeatTests: XCTestCase {
    private func engine(bpm: Double) throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        var show = Show(
            name: "Beat",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [],
            playbacks: [],
            pages: []
        )
        show.tapBPM = bpm
        return try Engine(show: show)
    }

    func testPositionAtTempo() throws {
        let e = try engine(bpm: 120)
        e.time = 2.6
        XCTAssertEqual(e.beatsElapsed(since: 0), 5.2, accuracy: 1e-9)
        XCTAssertEqual(e.beatPosition(since: 0, beatsPerBar: 4), [2, 2])
        XCTAssertEqual(e.beatPosition(since: 0, beatsPerBar: 3), [3, 2])
        XCTAssertTrue(e.beatFlash(since: 0, width: 0.25))
        e.time = 2.9
        XCTAssertFalse(e.beatFlash(since: 0, width: 0.25))
    }

    func testBeforeStartAndOtherTempo() throws {
        let e = try engine(bpm: 90)
        e.time = 1
        XCTAssertEqual(e.beatsElapsed(since: 3), 0)
        XCTAssertEqual(e.beatPosition(since: 3, beatsPerBar: 4), [1, 1])
        e.time = 10
        XCTAssertEqual(e.beatsElapsed(since: 2), 12, accuracy: 1e-9)
        XCTAssertEqual(e.beatPosition(since: 2, beatsPerBar: 4), [1, 4])
    }
}
