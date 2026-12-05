import XCTest
@testable import LightEngine

final class FaderSnapAtHalfTests: XCTestCase {
    private func engine() throws -> Engine {
        try testEngine(
            cues: [
                Cue(id: "base", name: "Base", fadeIn: 0, fadeOut: 0, fixtureValues: ["fw": ["gobo": CueCell(value: 0.2)]]),
                Cue(id: "look", name: "Look", fadeIn: 0, fadeOut: 0, fixtureValues: ["fw": ["dimmer": CueCell(value: 1), "gobo": CueCell(value: 0.8), "red": CueCell(value: 1)]]),
            ],
            playbacks: [
                Playback(id: "under", priority: 1, cueIDs: ["base"]),
                Playback(id: "top", priority: 5, cueIDs: ["look"]),
            ]
        )
    }

    func testGoboSwitchesAtHalfWhileDimmerScales() throws {
        let e = try engine()
        e.time = 0
        try e.go("under")
        try e.go("top")
        e.time = 30
        e.tick()
        try e.setFader("top", 0.4)
        near(e.value(fixture: "fw", attribute: "dimmer"), 0.4)
        near(e.value(fixture: "fw", attribute: "gobo"), 0.2)
        XCTAssertEqual(e.controllingPlayback(fixture: "fw", attribute: "gobo"), "under")
        try e.setFader("top", 0.5)
        near(e.value(fixture: "fw", attribute: "gobo"), 0.8)
        XCTAssertEqual(e.controllingPlayback(fixture: "fw", attribute: "gobo"), "top")
        try e.setFader("top", 1)
        near(e.value(fixture: "fw", attribute: "dimmer"), 1)
        near(e.value(fixture: "fw", attribute: "gobo"), 0.8)
    }

    func testFadeableColorStaysAtAnyFaderLevel() throws {
        let e = try engine()
        e.time = 0
        try e.go("top")
        e.time = 30
        e.tick()
        try e.setFader("top", 0.2)
        near(e.value(fixture: "fw", attribute: "red"), 1)
        near(e.value(fixture: "fw", attribute: "dimmer"), 0.2)
        XCTAssertEqual(e.controllingPlayback(fixture: "fw", attribute: "red"), "top")
    }
}
