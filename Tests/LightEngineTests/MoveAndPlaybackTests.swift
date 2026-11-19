import XCTest
@testable import LightEngine

final class MoveAndPlaybackTests: XCTestCase {
    private func mibSettings() -> ShowSettings {
        ShowSettings(mibDelay: 1, mibFade: 2, mibThreshold: 0.02)
    }

    func testMoveInBlackPrepositionsBeforeIntensity() throws {
        let engine = try testEngine(
            settings: mibSettings(),
            cues: [
                Cue(id: "dark", fixtureValues: ["mh": ["dimmer": CueCell(value: 0), "pan": CueCell(value: 0.2)]]),
                Cue(id: "up", fadeIn: 2, fadeOut: 2, fixtureValues: [
                    "mh": ["dimmer": CueCell(value: 1), "pan": CueCell(value: 0.8)],
                ]),
            ],
            playbacks: [Playback(id: "movers", priority: 20, cueIDs: ["dark", "up"], moveInBlack: true)]
        )
        engine.time = 0
        try engine.go("movers")
        engine.time = 10
        try engine.go("movers")
        near(engine.value(fixture: "mh", attribute: "pan"), 0.2)
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0)

        engine.time = 12
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "pan"), 0.5)
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0)

        engine.time = 13
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "pan"), 0.8)
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0)

        engine.time = 14
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "pan"), 0.8)
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0.5)

        engine.time = 15
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "pan"), 0.8)
        near(engine.value(fixture: "mh", attribute: "dimmer"), 1)
    }

    func testMoveInBlackCanPassADarkerLowerPlayback() throws {
        let engine = try testEngine(
            settings: mibSettings(),
            cues: [
                Cue(id: "base", fixtureValues: ["mh": ["dimmer": CueCell(value: 0), "pan": CueCell(value: 0.15)]]),
                Cue(id: "mark", fadeIn: 2, fixtureValues: ["mh": ["dimmer": CueCell(value: 1), "pan": CueCell(value: 0.8)]]),
            ],
            playbacks: [
                Playback(id: "baseline", priority: 10, cueIDs: ["base"], moveInBlack: false, activateAtStartup: true),
                Playback(id: "movers", priority: 40, cueIDs: ["mark"], moveInBlack: true),
            ]
        )
        engine.time = 0
        try engine.start()
        near(engine.value(fixture: "mh", attribute: "pan"), 0.15)
        engine.time = 10
        try engine.go("movers")
        engine.time = 12
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "pan"), 0.475)
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0)
    }

    func testMoveInBlackDoesNotStealALiveLook() throws {
        let engine = try testEngine(
            settings: ShowSettings(mibDelay: 1, mibFade: 3, mibThreshold: 0.02),
            cues: [
                Cue(id: "live", fixtureValues: ["mh": ["dimmer": CueCell(value: 1), "pan": CueCell(value: 0.2)]]),
                Cue(id: "next", fadeIn: 2, fixtureValues: ["mh": ["dimmer": CueCell(value: 1), "pan": CueCell(value: 0.9)]]),
            ],
            playbacks: [
                Playback(id: "a", priority: 10, cueIDs: ["live"], activateAtStartup: true),
                Playback(id: "b", priority: 50, cueIDs: ["next"], moveInBlack: true),
            ]
        )
        engine.time = 0
        try engine.start()
        engine.time = 10
        try engine.go("b")
        engine.time = 11
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "pan"), 0.55)
        near(engine.value(fixture: "mh", attribute: "dimmer"), 1)
    }

    func testNeverMoveInBlackAndDontPrePosition() throws {
        let flagged = Fixture(id: "mh", name: "Mover", typeID: "gen", modeID: "std", universe: 2, address: 1, neverMoveInBlack: true)
        let others = [
            Fixture(id: "fw", name: "Front", typeID: "gen", modeID: "std", universe: 1, address: 1),
            Fixture(id: "sp", name: "Special", typeID: "gen", modeID: "std", universe: 1, address: 20),
            flagged,
        ]
        let engine = try testEngine(
            settings: mibSettings(),
            fixtures: others,
            cues: [
                Cue(id: "dark", fixtureValues: ["mh": ["dimmer": CueCell(value: 0), "pan": CueCell(value: 0.2)]]),
                Cue(id: "up", fadeIn: 2, fixtureValues: ["mh": ["dimmer": CueCell(value: 1), "pan": CueCell(value: 0.8)]]),
            ],
            playbacks: [Playback(id: "movers", priority: 20, cueIDs: ["dark", "up"])]
        )
        engine.time = 0
        try engine.go("movers")
        engine.time = 10
        try engine.go("movers")
        engine.time = 11
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "pan"), 0.5)
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0.5)

        let skipped = try testEngine(
            settings: mibSettings(),
            cues: [
                Cue(id: "dark", fixtureValues: ["mh": ["dimmer": CueCell(value: 0), "pan": CueCell(value: 0.2)]]),
                Cue(id: "up", fadeIn: 2, dontPrePosition: true, fixtureValues: [
                    "mh": ["dimmer": CueCell(value: 1), "pan": CueCell(value: 0.8)],
                ]),
            ],
            playbacks: [Playback(id: "movers", priority: 20, cueIDs: ["dark", "up"])]
        )
        skipped.time = 0
        try skipped.go("movers")
        skipped.time = 10
        try skipped.go("movers")
        skipped.time = 11
        skipped.tick()
        near(skipped.value(fixture: "mh", attribute: "pan"), 0.5)
        near(skipped.value(fixture: "mh", attribute: "dimmer"), 0.5)
    }

    func testBlackoutWhileMoving() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "live", fixtureValues: ["mh": ["dimmer": CueCell(value: 1), "pan": CueCell(value: 0)]]),
                Cue(
                    id: "move",
                    fadeIn: 1,
                    fadeOut: 1,
                    blackoutWhileMoving: ["mh"],
                    fixtureValues: ["mh": ["dimmer": CueCell(value: 1), "pan": CueCell(value: 1)]]
                ),
            ],
            playbacks: [Playback(id: "movers", priority: 10, cueIDs: ["live", "move"], moveInBlack: false)]
        )
        engine.time = 0
        try engine.go("movers")
        engine.time = 10
        try engine.go("movers")

        engine.time = 10.5
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0.5)
        near(engine.value(fixture: "mh", attribute: "pan"), 0)

        engine.time = 11
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0)
        near(engine.value(fixture: "mh", attribute: "pan"), 0)

        engine.time = 11.5
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0)
        near(engine.value(fixture: "mh", attribute: "pan"), 0.5)

        engine.time = 12
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0)
        near(engine.value(fixture: "mh", attribute: "pan"), 1)

        engine.time = 12.5
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0.5)
        near(engine.value(fixture: "mh", attribute: "pan"), 1)

        engine.time = 13
        engine.tick()
        near(engine.value(fixture: "mh", attribute: "dimmer"), 1)
        near(engine.value(fixture: "mh", attribute: "pan"), 1)
    }

    func testFixtureBlackoutModeIsJustAStoredChannel() throws {
        let engine = try testEngine(
            cues: [Cue(id: "mode", fixtureValues: [
                "mh": ["dimmer": CueCell(value: 0), "blackoutMode": CueCell(value: 0.4)],
            ])],
            playbacks: [Playback(id: "movers", priority: 10, cueIDs: ["mode"])]
        )
        try engine.go("movers")
        near(engine.value(fixture: "mh", attribute: "blackoutMode"), 0.4)
        XCTAssertEqual(engine.dmx(universe: 2, address: 8), Int((0.4 * 255).rounded()))
    }

    func testExclusiveGroupWrapAndButtons() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "a", fadeOut: 0, fixtureValues: ["fw": ["dimmer": CueCell(value: 1)]]),
                Cue(id: "b", fadeOut: 0, fixtureValues: ["sp": ["dimmer": CueCell(value: 1)]]),
                Cue(id: "c1", fixtureValues: ["mh": ["dimmer": CueCell(value: 0.2)]]),
                Cue(id: "c2", fixtureValues: ["mh": ["dimmer": CueCell(value: 0.4)]]),
                Cue(id: "c3", fixtureValues: ["mh": ["dimmer": CueCell(value: 0.6)]]),
            ],
            playbacks: [
                Playback(id: "a", priority: 10, cueIDs: ["a"], exclusiveGroup: "bus", button: .toggle),
                Playback(id: "b", priority: 10, cueIDs: ["b"], exclusiveGroup: "bus"),
                Playback(id: "list", priority: 5, cueIDs: ["c1", "c2", "c3"], wrapAround: true),
            ]
        )
        try engine.go("a")
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        try engine.go("b")
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 1)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "a" }?.active, false)

        try engine.go("list")
        try engine.go("list")
        try engine.go("list")
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "list" }?.cueNumber, 3)
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0.6)
        try engine.go("list")
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "list" }?.cueNumber, 1)
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0.2)
        try engine.goto("list", cue: 2)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "list" }?.cueNumber, 2)
        try engine.back("list")
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "list" }?.cueNumber, 1)

        try engine.toggle("a")
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "a" }?.active, true)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 0)
        try engine.toggle("a")
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "a" }?.active, false)
    }

    func testTempAndActivateAtStartup() throws {
        let engine = try testEngine(
            cues: [Cue(id: "look", fadeIn: 0, fadeOut: 2, fixtureValues: ["fw": ["dimmer": CueCell(value: 1)]])],
            playbacks: [Playback(id: "main", priority: 10, cueIDs: ["look"], activateAtStartup: true, button: .temp)]
        )
        try engine.start()
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        try engine.press("main", down: true)
        engine.time = 4
        try engine.press("main", down: false)
        engine.time = 5
        engine.tick()
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.5)
    }
}
