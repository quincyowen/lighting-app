import XCTest
@testable import LightEngine

final class OS2LWiringTests: XCTestCase {
    private func engine() throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let show = Show(
            name: "DJ",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [],
            playbacks: [],
            pages: []
        )
        return try Engine(show: show)
    }

    func testBeatSetsTempo() throws {
        let e = try engine()
        XCTAssertEqual(e.tapBPM, 120)
        XCTAssertTrue(e.ingestOS2L(text: #"{"evt":"beat","change":false,"pos":3,"bpm":128}"#))
        XCTAssertEqual(e.os2l.beatPos, 3)
        XCTAssertEqual(e.tapBPM, 128, accuracy: 1e-9)
        XCTAssertTrue(e.ingestOS2L(.beat(change: true, pos: 4, bpm: 900, strength: 1)))
        XCTAssertEqual(e.tapBPM, 300, accuracy: 1e-9)
        XCTAssertTrue(e.ingestOS2L(.beat(change: false, pos: 5, bpm: 0, strength: 0)))
        XCTAssertEqual(e.tapBPM, 300, accuracy: 1e-9)
        XCTAssertEqual(e.os2l.beatPos, 5)
    }

    func testButtonsCommandsAndBadText() throws {
        let e = try engine()
        XCTAssertTrue(e.ingestOS2L(text: #"{"evt":"btn","name":"Strobe","state":"on"}"#))
        XCTAssertEqual(e.os2l.buttons["Strobe"], true)
        XCTAssertFalse(e.ingestOS2L(.command(id: 7, param: 0.5)))
        XCTAssertEqual(e.os2l.commands[7], 0.5)
        XCTAssertEqual(e.tapBPM, 120)
        XCTAssertFalse(e.ingestOS2L(text: "nonsense"))
    }
}
