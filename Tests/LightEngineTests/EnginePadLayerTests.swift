import XCTest
@testable import LightEngine

final class EnginePadLayerTests: XCTestCase {
    func makeEngine() throws -> Engine {
        try testEngine(
            cues: [Cue(id: "look", fixtureValues: ["fw": ["dimmer": CueCell(value: 0.2)]])],
            playbacks: [Playback(id: "main", priority: 1, cueIDs: ["look"])]
        )
    }

    func testDisabledByDefault() throws {
        let engine = try makeEngine()
        try engine.go("main")
        XCTAssertFalse(engine.padLayer.enabled)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.2)
    }

    func testPadRaisesDimmerHTP() throws {
        let engine = try makeEngine()
        try engine.go("main")
        var layer = PadOutputLayer(fixtureIDs: ["fw", "sp"])
        layer.enabled = true
        layer.intensities = [0.8, 0.5]
        engine.setPadLayer(layer)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.8)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 0.5)
        layer.enabled = false
        engine.setPadLayer(layer)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.2)
    }

    func testBlackoutStillWins() throws {
        let engine = try makeEngine()
        var layer = PadOutputLayer(fixtureIDs: ["fw"])
        layer.enabled = true
        layer.intensities = [1]
        engine.setPadLayer(layer)
        engine.setBlackout(true)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0)
    }
}
