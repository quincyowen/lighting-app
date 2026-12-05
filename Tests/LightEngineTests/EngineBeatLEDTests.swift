import XCTest
@testable import LightEngine

final class EngineBeatLEDTests: XCTestCase {
    private func engine() throws -> Engine {
        try Engine(show: Show(name: "Beat", fixtureTypes: [], fixtures: [], cues: [], playbacks: [], pages: []))
    }

    func testDownbeatBrighter() throws {
        let e = try engine()
        e.time = 0.05
        XCTAssertEqual(e.midiBeatLED(since: 0, channel: 1, note: 60), [0x90, 60, 127])
        e.time = 0.55
        XCTAssertEqual(e.midiBeatLED(since: 0, channel: 1, note: 60), [0x90, 60, 40])
        e.time = 2.05
        XCTAssertEqual(e.midiBeatLED(since: 0, channel: 1, note: 60), [0x90, 60, 127])
    }

    func testOffBetweenBeatsAndBarLength() throws {
        let e = try engine()
        e.time = 0.3
        XCTAssertEqual(e.midiBeatLED(since: 0, channel: 1, note: 60), [0x90, 60, 0])
        e.time = 11.05
        XCTAssertEqual(e.midiBeatLED(since: 10, channel: 3, note: 1, beatsPerBar: 2), [0x92, 1, 127])
        e.time = 11.55
        XCTAssertEqual(e.midiBeatLED(since: 10, channel: 3, note: 1, beatsPerBar: 2, width: 0.05), [0x92, 1, 0])
    }
}
