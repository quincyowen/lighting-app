import XCTest
@testable import LightEngine

final class TimingAndTrackingTests: XCTestCase {
    func testDelayFadeSnapAndDimmerDown() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "from", fixtureValues: [
                    "fw": [
                        "dimmer": CueCell(value: 1),
                        "red": CueCell(value: 0),
                        "gobo": CueCell(value: 0),
                    ],
                ]),
                Cue(
                    id: "to",
                    fadeIn: 4,
                    fadeOut: 2,
                    delay: 2,
                    snapDelay: 1,
                    fixtureValues: [
                        "fw": [
                            "dimmer": CueCell(value: 0),
                            "red": CueCell(value: 1),
                            "gobo": CueCell(value: 1),
                        ],
                    ]
                ),
            ],
            playbacks: [Playback(id: "main", priority: 10, cueIDs: ["from", "to"])]
        )
        engine.time = 0
        try engine.go("main")
        engine.time = 5
        try engine.go("main")

        engine.time = 6
        engine.tick()
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        near(engine.value(fixture: "fw", attribute: "red"), 0)
        near(engine.value(fixture: "fw", attribute: "gobo"), 0)

        engine.time = 7
        engine.tick()
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        near(engine.value(fixture: "fw", attribute: "gobo"), 0)

        engine.time = 8
        engine.tick()
        near(engine.value(fixture: "fw", attribute: "gobo"), 1)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.5)
        near(engine.value(fixture: "fw", attribute: "red"), 0.25)

        engine.time = 9
        engine.tick()
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0)
        near(engine.value(fixture: "fw", attribute: "red"), 0.5)
    }

    func testPerAttributeFadeOverride() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "from", fixtureValues: ["fw": ["dimmer": CueCell(value: 0), "pan": CueCell(value: 0)]]),
                Cue(id: "to", fadeIn: 10, fixtureValues: [
                    "fw": [
                        "dimmer": CueCell(value: 1),
                        "pan": CueCell(value: 1, fade: 0),
                    ],
                ]),
            ],
            playbacks: [Playback(id: "main", priority: 1, cueIDs: ["from", "to"])]
        )
        engine.time = 0
        try engine.go("main")
        engine.time = 3
        try engine.go("main")
        engine.time = 4
        engine.tick()
        near(engine.value(fixture: "fw", attribute: "pan"), 1)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.1)
    }

    func testMasterFaderScalesDimmerOnly() throws {
        let engine = try testEngine(
            cues: [Cue(id: "look", fixtureValues: [
                "fw": ["dimmer": CueCell(value: 1), "red": CueCell(value: 1)],
            ])],
            playbacks: [Playback(id: "main", priority: 1, cueIDs: ["look"], moveInBlack: false, fader: 0.5)]
        )
        try engine.go("main")
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.5)
        near(engine.value(fixture: "fw", attribute: "red"), 1)
    }

    func testManualFaderSnapsAtHalf() throws {
        let engine = try testEngine(
            cues: [Cue(id: "look", fixtureValues: [
                "fw": ["dimmer": CueCell(value: 1), "gobo": CueCell(value: 1)],
            ])],
            playbacks: [Playback(id: "main", priority: 1, cueIDs: ["look"], fader: 0, faderMode: .manual)]
        )
        try engine.setFader("main", 0)
        try engine.go("main")
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0)
        near(engine.value(fixture: "fw", attribute: "gobo"), 0)
        try engine.setFader("main", 0.25)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.25)
        near(engine.value(fixture: "fw", attribute: "gobo"), 0)
        try engine.setFader("main", 0.49)
        near(engine.value(fixture: "fw", attribute: "gobo"), 0)
        try engine.setFader("main", 0.5)
        near(engine.value(fixture: "fw", attribute: "gobo"), 1)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.5)
    }

    func testTrackingCueOnlyAndReleaseMarker() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "c1", fixtureValues: [
                    "fw": [
                        "dimmer": CueCell(value: 1),
                        "red": CueCell(value: 1),
                        "green": CueCell(value: 0.2),
                    ],
                ]),
                Cue(id: "c2", fixtureValues: ["fw": ["blue": CueCell(value: 1)]]),
                Cue(id: "c3", cueOnly: true, fixtureValues: ["fw": ["green": CueCell(value: 1)]]),
                Cue(id: "c4", fixtureValues: ["fw": ["dimmer": CueCell(value: 0.5)]]),
                Cue(id: "c5", fixtureValues: ["fw": ["red": .release()]]),
            ],
            playbacks: [Playback(id: "list", priority: 10, cueIDs: ["c1", "c2", "c3", "c4", "c5"], tracking: true, moveInBlack: false)]
        )
        try engine.go("list")
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        near(engine.value(fixture: "fw", attribute: "red"), 1)

        try engine.go("list")
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        near(engine.value(fixture: "fw", attribute: "red"), 1)
        near(engine.value(fixture: "fw", attribute: "blue"), 1)
        near(engine.value(fixture: "fw", attribute: "green"), 0.2)

        try engine.go("list")
        near(engine.value(fixture: "fw", attribute: "green"), 1)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)

        try engine.go("list")
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.5)
        near(engine.value(fixture: "fw", attribute: "green"), 0.2)
        near(engine.value(fixture: "fw", attribute: "blue"), 1)
        near(engine.value(fixture: "fw", attribute: "red"), 1)

        try engine.go("list")
        near(engine.value(fixture: "fw", attribute: "red"), 0)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.5)
        near(engine.value(fixture: "fw", attribute: "blue"), 1)
    }

    func testTrackingOffReleasesAttributesTheNewCueDoesNotStore() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "c1", fixtureValues: ["fw": ["dimmer": CueCell(value: 1), "red": CueCell(value: 1)]]),
                Cue(id: "c2", fixtureValues: ["fw": ["blue": CueCell(value: 1)]]),
            ],
            playbacks: [Playback(id: "list", priority: 10, cueIDs: ["c1", "c2"], tracking: false)]
        )
        try engine.go("list")
        try engine.go("list")
        near(engine.value(fixture: "fw", attribute: "blue"), 1)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0)
        near(engine.value(fixture: "fw", attribute: "red"), 0)
    }

    func testFullRigFillsDefaults() throws {
        let engine = try testEngine(
            cues: [Cue(id: "rig", fullRig: true, fixtureValues: ["fw": ["dimmer": CueCell(value: 0.3)]])],
            playbacks: [Playback(id: "main", priority: 5, cueIDs: ["rig"], moveInBlack: false)]
        )
        try engine.go("main")
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.3)
        near(engine.value(fixture: "fw", attribute: "red"), 0)
        near(engine.value(fixture: "mh", attribute: "pan"), 0)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 0)
    }
}
