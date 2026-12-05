import XCTest
@testable import LightEngine

final class EffectPadMapTests: XCTestCase {
    func placed(_ id: String, address: Int, x: Double, y: Double) -> Fixture {
        Fixture(id: id, typeID: "gen", modeID: "std", universe: 1, address: address, stageX: x, stageY: y)
    }

    func paintedPad() -> EffectPad {
        var pad = EffectPad(width: 21, height: 11, master: 1, palette: [PadRGB(0, 0, 1)])
        pad.brush = .dot
        pad.beginStroke(x: 0.5, y: 0.5)
        return pad
    }

    func testBothNeighborsUnderTheStrokeAreMapped() {
        let fixtures = [
            placed("left", address: 1, x: 0.5, y: 0.5),
            placed("right", address: 10, x: 0.52, y: 0.5),
            placed("far", address: 20, x: 0.95, y: 0.95),
        ]
        let layer = paintedPad().outputLayer(fixtures: fixtures, room: .default)
        XCTAssertEqual(layer.fixtureIDs, ["left", "right", "far"])
        XCTAssertEqual(layer.mode, .htp)
        XCTAssertEqual(layer.colorMix, .blend)
        XCTAssertEqual(layer.intensities[0], 1, accuracy: 0.001)
        XCTAssertGreaterThan(layer.intensities[1], 0.8)
        XCTAssertEqual(layer.intensities[2], 0, accuracy: 0.001)
        XCTAssertEqual(layer.colors[0], PadRGB(0, 0, 1))
    }

    func rig(_ spots: [(String, Int, Double, Double)]) -> [Fixture] {
        let named = Dictionary(uniqueKeysWithValues: spots.map { ($0.0, placed($0.0, address: $0.1, x: $0.2, y: $0.3)) })
        let fallback = [
            ("fw", 1, 0.5, 0.5),
            ("sp", 20, 0.92, 0.9),
            ("mh", 40, 0.08, 0.08),
        ]
        return fallback.map { id, address, x, y in
            named[id] ?? placed(id, address: address, x: x, y: y)
        }
    }

    func testMasterScalesTheMergedDimmer() throws {
        let fixtures = rig([
            ("fw", 1, 0.5, 0.5),
            ("sp", 20, 0.92, 0.9),
        ])
        let engine = try testEngine(
            fixtures: fixtures,
            cues: [Cue(id: "look", fixtureValues: [
                "fw": ["dimmer": CueCell(value: 0.2), "red": CueCell(value: 1)],
            ])],
            playbacks: [Playback(id: "main", priority: 1, cueIDs: ["look"], moveInBlack: false)]
        )
        try engine.go("main")
        var pad = paintedPad()
        pad.master = 0.5
        engine.setEffectPad(pad)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.5)
        near(engine.value(fixture: "fw", attribute: "red"), 0.5)
        near(engine.value(fixture: "fw", attribute: "blue"), 0.5)
        near(engine.value(fixture: "fw", attribute: "green"), 0)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 0)
        engine.setEffectPad(pad, enabled: false)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.2)
        near(engine.value(fixture: "fw", attribute: "red"), 1)
    }

    func testFullStrokeTakesThePaintColor() throws {
        let engine = try testEngine(
            fixtures: rig([("fw", 1, 0.5, 0.5)]),
            cues: [Cue(id: "look", fixtureValues: ["fw": ["dimmer": CueCell(value: 0.2), "red": CueCell(value: 1)]])],
            playbacks: [Playback(id: "main", priority: 1, cueIDs: ["look"], moveInBlack: false)]
        )
        try engine.go("main")
        engine.setEffectPad(paintedPad())
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        near(engine.value(fixture: "fw", attribute: "red"), 0)
        near(engine.value(fixture: "fw", attribute: "blue"), 1)
    }

    func testParkBeatsThePadAndBlackoutStillWins() throws {
        let engine = try testEngine(
            fixtures: rig([("fw", 1, 0.5, 0.5)]),
            cues: [],
            playbacks: []
        )
        try engine.park(fixture: "fw", attribute: "dimmer", value: 0.2)
        engine.setEffectPad(paintedPad())
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.2)
        near(engine.value(fixture: "fw", attribute: "blue"), 1)
        engine.setBlackout(true)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0)
    }

    func testDarkerPadDoesNotPullAPlaybackDown() throws {
        let engine = try testEngine(
            fixtures: rig([("fw", 1, 0.5, 0.5)]),
            cues: [Cue(id: "look", fixtureValues: ["fw": ["dimmer": CueCell(value: 0.85)]])],
            playbacks: [Playback(id: "main", priority: 1, cueIDs: ["look"], moveInBlack: false)]
        )
        try engine.go("main")
        var pad = paintedPad()
        pad.master = 0.25
        engine.setEffectPad(pad)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.85)
    }
}
