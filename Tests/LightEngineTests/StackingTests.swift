import XCTest
@testable import LightEngine

final class StackingTests: XCTestCase {
    func testOverlayWinsOnlyItsAttributesAndReleasesToBaseline() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "base", name: "Base", fullRig: true, fixtureValues: [
                    "fw": [
                        "dimmer": CueCell(value: 0.8),
                        "red": CueCell(value: 1),
                        "green": CueCell(value: 0.25),
                        "blue": CueCell(value: 0),
                    ],
                    "sp": ["dimmer": CueCell(value: 0.2)],
                ]),
                Cue(id: "spec", fixtureValues: ["sp": ["dimmer": CueCell(value: 0.9)]]),
                Cue(
                    id: "over",
                    fadeIn: 0,
                    fadeOut: 4,
                    groupValues: ["front": [
                        "dimmer": CueCell(value: 1),
                        "red": CueCell(value: 0),
                        "blue": CueCell(value: 1),
                    ]]
                ),
            ],
            playbacks: [
                Playback(id: "baseline", priority: 10, cueIDs: ["base"], moveInBlack: false, activateAtStartup: true),
                Playback(id: "specials", priority: 30, cueIDs: ["spec"], moveInBlack: false),
                Playback(id: "overlay", priority: 50, cueIDs: ["over"], moveInBlack: false),
            ]
        )

        engine.time = 0
        try engine.start()
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.8)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 0.2)

        try engine.go("specials")
        near(engine.value(fixture: "sp", attribute: "dimmer"), 0.9)

        try engine.setFader("baseline", 0.5)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.4)
        near(engine.value(fixture: "fw", attribute: "green"), 0.25)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 0.9)

        engine.time = 10
        try engine.go("overlay")
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        near(engine.value(fixture: "fw", attribute: "red"), 0)
        near(engine.value(fixture: "fw", attribute: "blue"), 1)
        near(engine.value(fixture: "fw", attribute: "green"), 0.25)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 0.9)

        engine.time = 20
        try engine.release("overlay")
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 0.9)

        engine.time = 22
        engine.tick()
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.7)
        near(engine.value(fixture: "fw", attribute: "red"), 0.5)
        near(engine.value(fixture: "fw", attribute: "blue"), 0.5)
        near(engine.value(fixture: "fw", attribute: "green"), 0.25)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 0.9)

        engine.time = 24
        engine.tick()
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.4)
        near(engine.value(fixture: "fw", attribute: "red"), 1)
        near(engine.value(fixture: "fw", attribute: "blue"), 0)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 0.9)
        let special = try XCTUnwrap(engine.stream.latest?.playbacks.first { $0.id == "specials" })
        XCTAssertTrue(special.active)
        XCTAssertFalse(special.releasing)
    }

    func testLatestActivationWinsEqualPriority() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "a", fixtureValues: ["fw": ["red": CueCell(value: 0.2)]]),
                Cue(id: "b", fixtureValues: ["fw": ["red": CueCell(value: 0.8)]]),
            ],
            playbacks: [
                Playback(id: "a", priority: 10, cueIDs: ["a"]),
                Playback(id: "b", priority: 10, cueIDs: ["b"]),
            ]
        )
        engine.time = 0
        try engine.go("a")
        near(engine.value(fixture: "fw", attribute: "red"), 0.2)
        engine.time = 1
        try engine.go("b")
        near(engine.value(fixture: "fw", attribute: "red"), 0.8)
    }

    func testDimmerHTPLetsALowerPlaybackRaiseIntensity() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "ltp", fixtureValues: [
                    "fw": ["dimmer": CueCell(value: 0.2), "red": CueCell(value: 0.2)],
                ]),
                Cue(id: "htp", fixtureValues: [
                    "fw": ["dimmer": CueCell(value: 0.8), "red": CueCell(value: 1)],
                ]),
            ],
            playbacks: [
                Playback(id: "ltp", priority: 100, cueIDs: ["ltp"], moveInBlack: false),
                Playback(id: "htp", priority: 10, cueIDs: ["htp"], moveInBlack: false, dimmerHTP: true),
            ]
        )
        try engine.go("ltp")
        try engine.go("htp")
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.8)
        near(engine.value(fixture: "fw", attribute: "red"), 0.2)

        try engine.release("htp")
        try engine.release("ltp")
        let higher = try testEngine(
            cues: [
                Cue(id: "ltp", fixtureValues: ["fw": ["dimmer": CueCell(value: 0.9)]]),
                Cue(id: "htp", fixtureValues: ["fw": ["dimmer": CueCell(value: 0.4)]]),
            ],
            playbacks: [
                Playback(id: "ltp", priority: 100, cueIDs: ["ltp"], moveInBlack: false),
                Playback(id: "htp", priority: 10, cueIDs: ["htp"], moveInBlack: false, dimmerHTP: true),
            ]
        )
        try higher.go("ltp")
        try higher.go("htp")
        near(higher.value(fixture: "fw", attribute: "dimmer"), 0.9)
    }

    func testProgrammerParkMasterAndBlackout() throws {
        let engine = try testEngine(
            cues: [Cue(id: "look", fixtureValues: [
                "fw": ["dimmer": CueCell(value: 0.5), "pan": CueCell(value: 0.4)],
            ])],
            playbacks: [Playback(id: "main", priority: 10, cueIDs: ["look"], moveInBlack: false, activateAtStartup: true)]
        )
        try engine.start()
        try engine.setProgrammer(fixture: "fw", attribute: "dimmer", value: 1)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.5)
        engine.setProgrammerEnabled(true)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        engine.setProgrammerEnabled(false)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.5)

        engine.setProgrammerEnabled(true)
        try engine.park(fixture: "fw", attribute: "dimmer", value: 0.2)
        try engine.park(fixture: "fw", attribute: "pan", value: 0.1)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.2)
        near(engine.value(fixture: "fw", attribute: "pan"), 0.1)

        engine.setGrandMaster(0.5)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.1)
        near(engine.value(fixture: "fw", attribute: "pan"), 0.1)
        engine.setBlackout(true)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0)
        near(engine.value(fixture: "fw", attribute: "pan"), 0.1)
    }

    func testRelativeEffectThenBlackout() throws {
        let engine = try testEngine(
            cues: [Cue(id: "look", fixtureValues: ["fw": ["dimmer": CueCell(value: 0.5)]])],
            playbacks: [Playback(id: "main", priority: 10, cueIDs: ["look"])]
        )
        engine.time = 0
        try engine.go("main")
        engine.setEffect(Effect(
            id: "pulse",
            attributes: [FixtureAttribute(fixture: "fw", attribute: "dimmer")],
            waveform: .sine,
            speedHz: 1,
            size: 0.1,
            phase: 0.25
        ))
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.6)
        engine.setBlackout(true)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0)
    }

    func testPageChangeDoesNotStopPlaybacks() throws {
        let engine = try testEngine(
            cues: [Cue(id: "look", fixtureValues: ["fw": ["dimmer": CueCell(value: 0.7)]])],
            playbacks: [Playback(id: "main", priority: 10, cueIDs: ["look"])]
        )
        try engine.go("main")
        let before = engine.value(fixture: "fw", attribute: "dimmer")
        try engine.setPage(1)
        near(engine.value(fixture: "fw", attribute: "dimmer"), before ?? -1)
        XCTAssertEqual(engine.stream.latest?.page, 1)
        XCTAssertEqual(engine.stream.latest?.playbacks.first?.active, true)
    }

    func testAddressConflictIsRejected() throws {
        let show = Show(
            name: "Bad",
            fixtureTypes: [genericType()],
            fixtures: [
                Fixture(id: "a", typeID: "gen", modeID: "std", universe: 1, address: 1),
                Fixture(id: "b", typeID: "gen", modeID: "std", universe: 1, address: 4),
            ],
            cues: [Cue(id: "c", fixtureValues: ["a": ["dimmer": CueCell(value: 1)]])],
            playbacks: [Playback(id: "p", priority: 1, cueIDs: ["c"])]
        )
        XCTAssertThrowsError(try Engine(show: show))
    }
}
