import XCTest
@testable import LightEngine

final class ConsoleParityTests: XCTestCase {
    func testFixtureFlagsIdentifyAndMaster() throws {
        var fixture = Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1, disabled: true, ignoreGrandMaster: true, pixelsWide: 8, pixelsHigh: 2)
        XCTAssertEqual(fixture.pixelsWide, 8)
        fixture.disabled = false
        let engine = try Engine(show: Show(
            name: "Desk",
            fixtureTypes: [FixtureType(id: "t", name: "T", modes: [
                FixtureMode(id: "m", channels: [
                    ChannelDef(attribute: "dimmer", kind: .intensity, highlight: 1),
                    ChannelDef(attribute: "pan", kind: .position),
                ]),
            ])],
            fixtures: [
                fixture,
                Fixture(id: "b", typeID: "t", modeID: "m", universe: 1, address: 3),
            ],
            cues: [Cue(id: "on", fadeIn: 0, fixtureValues: [
                "a": ["dimmer": CueCell(value: 1)],
                "b": ["dimmer": CueCell(value: 1)],
            ], modifier: LookModifier(dimmerScale: 0.5))],
            playbacks: [Playback(id: "go", priority: 10, cueIDs: ["on"], moveInBlack: false)]
        ))
        try engine.go("go")
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 0.5, accuracy: 0.02)
        engine.setGrandMaster(0)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 0.5, accuracy: 0.02)
        XCTAssertEqual(engine.value(fixture: "b", attribute: "dimmer") ?? 1, 0, accuracy: 0.02)
        engine.setGrandMaster(1)
        engine.identify("b", on: true)
        engine.setBlackout(true)
        XCTAssertEqual(engine.dmx(universe: 1, address: 3), 255)
        var parked = engine.show.fixtures[0]
        parked.disabled = true
        XCTAssertTrue(parked.disabled)
        engine.solo(["a"], on: true)
        XCTAssertEqual(engine.value(fixture: "b", attribute: "dimmer") ?? 1, 1, accuracy: 0.02)
        engine.setBlackout(false)
        engine.highlight(["a"], on: true)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 1, accuracy: 0.02)
        engine.setBlind(true)
        try engine.setProgrammer(fixture: "b", attribute: "dimmer", value: 0.2)
        XCTAssertNotEqual(engine.value(fixture: "b", attribute: "dimmer") ?? 0, 0.2, accuracy: 0.05)
    }

    func testStoreTrackingSelectionAndTempo() {
        var cue = Cue(id: "c1", fixtureValues: ["a": ["dimmer": CueCell(value: 1)]])
        let stored = ConsoleParity.write(cue, mode: .store, programmer: ["a": ["pan": 0.25]])
        XCTAssertNil(stored.fixtureValues["a"]?["dimmer"])
        XCTAssertEqual(stored.fixtureValues["a"]?["pan"]?.value, 0.25)
        cue = ConsoleParity.write(cue, mode: .merge, programmer: ["a": ["pan": 0.4]])
        XCTAssertEqual(cue.fixtureValues["a"]?["dimmer"]?.value, 1)
        XCTAssertEqual(cue.fixtureValues["a"]?["pan"]?.value, 0.4)
        cue = ConsoleParity.write(cue, mode: .update, programmer: ["a": ["dimmer": 0.2]])
        XCTAssertEqual(cue.fixtureValues["a"]?["dimmer"]?.value, 0.2)
        let second = Cue(id: "c2")
        let sheet = ConsoleParity.tracking(cues: [cue, second])
        XCTAssertTrue(sheet.contains { $0.cueID == "c2" && $0.attribute == "dimmer" && $0.tracked && abs($0.value - 0.2) < 0.001 })
        let fixtures = [
            Fixture(id: "near", name: "Front", typeID: "par", modeID: "m", universe: 1, address: 1, xMM: 0, yMM: 0, zMM: 0),
            Fixture(id: "far", name: "Back", typeID: "spot", modeID: "m", universe: 1, address: 10, xMM: 5_000, yMM: 0, zMM: 0),
        ]
        XCTAssertEqual(ConsoleParity.matching(fixtures, typeID: "par"), ["near"])
        XCTAssertEqual(ConsoleParity.matching(fixtures, name: "back"), ["far"])
        XCTAssertEqual(ConsoleParity.matching(fixtures, near: (0, 0, 0), radius: 100), ["near"])
        var tempo = TapTempo()
        _ = tempo.tap(at: 0)
        XCTAssertEqual(tempo.tap(at: 0.5), 120, accuracy: 0.1)
        let voices = ConsoleParity.parseMIDI([0x90, 60, 100, 0xB0, 7, 64, 0xC0, 4, 0xE0, 0, 64, 0xF8])
        XCTAssertEqual(voices.count, 5)
        XCTAssertEqual(ConsoleParity.fourteenBit(msb: 64, lsb: 0), 8192)
        XCTAssertEqual(ConsoleParity.jog(value: 3), 3)
        XCTAssertEqual(ConsoleParity.jog(value: 70), -58)
        XCTAssertEqual(ConsoleParity.sacnPriority(universe: 2, settings: ShowSettings(sacnPriority: 100), outputs: [UniverseOutput(universe: 2, sacnPriority: 150, refreshHz: 30)]), 150)
    }

    func testSequenceDMXLearnAndPaste() throws {
        let engine = try Engine(show: Show(
            name: "Seq",
            fixtureTypes: [FixtureType(id: "t", name: "T", modes: [
                FixtureMode(id: "m", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
            ])],
            fixtures: [Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1)],
            presets: [
                Preset(id: "one", fixtureValues: ["a": ["dimmer": CueCell(value: 1)]], exclusiveGroup: "looks", live: true),
                Preset(id: "two", fixtureValues: ["a": ["dimmer": CueCell(value: 0.25)]], exclusiveGroup: "looks", live: true),
            ],
            cues: [Cue(id: "idle", fadeIn: 0)],
            playbacks: [Playback(id: "go", priority: 10, cueIDs: ["idle"], moveInBlack: false)],
            sequences: [Sequence(id: "chase", steps: [SequenceStep(presetID: "one", hold: 1), SequenceStep(presetID: "two", hold: 1)], timing: .seconds)]
        ))
        try engine.startSequence("chase")
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 1, accuracy: 0.02)
        engine.clearProgrammer()
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 1, accuracy: 0.02)
        try engine.recallPreset("two")
        engine.clearProgrammer()
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 0.25, accuracy: 0.02)
        engine.time = 0
        _ = engine.tapTempo()
        engine.time = 0.5
        XCTAssertEqual(engine.tapTempo(), 120, accuracy: 1)
        engine.learningDMX = true
        engine.observeDMX(universe: 1, slots: [0, 200])
        XCTAssertEqual(engine.learnedDMX?.universe, 1)
        XCTAssertEqual(engine.learnedDMX?.address, 2)
        XCTAssertFalse(engine.controlLog.isEmpty)
        try engine.setProgrammer(fixture: "a", attribute: "dimmer", value: 0.7)
        let copied = engine.programmerSnapshot()
        engine.clearProgrammer()
        engine.pasteProgrammer(copied, onto: ["a"])
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 0.7, accuracy: 0.02)
        let sharedType = FixtureType(id: "t", name: "T", modes: [
            FixtureMode(id: "m", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let overlap = Show(
            name: "Share",
            fixtureTypes: [sharedType],
            fixtures: [
                Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1, sharedAddress: true),
                Fixture(id: "b", typeID: "t", modeID: "m", universe: 1, address: 1, sharedAddress: true),
            ],
            cues: [Cue(id: "idle")],
            playbacks: [Playback(id: "go", priority: 1, cueIDs: ["idle"], moveInBlack: false)]
        )
        XCTAssertNoThrow(try ShowIndex(overlap))
        var refused = overlap
        refused.fixtures[1].sharedAddress = false
        XCTAssertThrowsError(try ShowIndex(refused))
        engine.setFreeze(true)
        let frozen = engine.dmx(universe: 1, address: 1)
        try engine.setProgrammer(fixture: "a", attribute: "dimmer", value: 0)
        XCTAssertEqual(engine.dmx(universe: 1, address: 1), frozen)
    }
}
