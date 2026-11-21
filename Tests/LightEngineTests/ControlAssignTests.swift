import XCTest
@testable import LightEngine

final class ControlAssignTests: XCTestCase {
    func testMIDINoteOSCAndCompanionShareTheHotkeyStore() throws {
        let engine = try desk()
        engine.learnHotkey(HotkeyLearn(action: .go, mode: .press, playbackID: "main"))
        let note = try engine.handleMIDI(channel: 2, note: 60, velocity: 100, noteOn: true)
        XCTAssertTrue(note.learned)
        XCTAssertEqual(note.bindings.count, 1)
        XCTAssertEqual(note.bindings[0].input, .midiNote)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 0, accuracy: 0.01)
        try engine.handleMIDI(channel: 2, note: 60, velocity: 100, noteOn: true)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 1, accuracy: 0.01)

        engine.learnHotkey(HotkeyLearn(action: .blackout, mode: .toggle))
        let osc = try engine.handleOSC(OSC.encode(OSCMessage(address: "/ableton/go")))
        XCTAssertTrue(osc.learned)
        XCTAssertEqual(osc.bindings.last?.input, .osc)
        _ = try engine.handleOSC(OSC.encode(OSCMessage(address: "/ableton/go")))
        XCTAssertTrue(engine.blackout)

        engine.learnHotkey(HotkeyLearn(action: .selectGroup, mode: .press, groupID: "all"))
        let deck = try engine.handleCompanion(button: "3", down: true)
        XCTAssertTrue(deck.learned)
        XCTAssertEqual(deck.bindings.last?.input, .companion)
        _ = try engine.handleCompanion(button: "3", down: true)
        XCTAssertEqual(engine.hotkeyGroupID, "all")
        let throughOSC = try engine.handleOSC(OSC.encode(OSCMessage(address: "/streamdeck/3", arguments: [.int(1)])))
        XCTAssertFalse(throughOSC.learned)
        XCTAssertEqual(throughOSC.commands.first, .selectGroup("all"))
    }

    func testCCFaderPresetReplaceAndClear() throws {
        let engine = try desk()
        engine.learnHotkey(HotkeyLearn(action: .fader, mode: .press, playbackID: "main", level: 1))
        XCTAssertTrue(try engine.handleMIDIControl(channel: 1, controller: 7, value: 64).learned)
        _ = try engine.handleMIDIControl(channel: 1, controller: 7, value: 64)
        XCTAssertEqual(engine.snapshotPlayback("main")?.fader ?? 0, 0.5, accuracy: 0.02)
        engine.learnHotkey(HotkeyLearn(action: .preset, mode: .press, presetID: "full"))
        XCTAssertTrue(try engine.handleOSC(OSC.encode(OSCMessage(address: "/cue/full"))).learned)
        _ = try engine.handleOSC(OSC.encode(OSCMessage(address: "/cue/full")))
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 1, accuracy: 0.01)

        engine.learnHotkey(HotkeyLearn(action: .go, mode: .press, playbackID: "main"))
        _ = try engine.handleHotkey(HotkeyChord(key: "g"), down: true)
        engine.learnHotkey(HotkeyLearn(action: .go, mode: .hold, playbackID: "main", replace: true))
        let replaced = try engine.handleMIDI(channel: 1, note: 10, velocity: 127, noteOn: true)
        XCTAssertEqual(replaced.bindings.filter { $0.action == .go && $0.playbackID == "main" }.count, 1)
        XCTAssertEqual(replaced.bindings.first { $0.action == .go }?.input, .midiNote)
        XCTAssertFalse(replaced.bindings.contains { $0.input == .key && $0.chord.key == "g" })

        let cleared = engine.clearControls(HotkeyLearn(action: .go, playbackID: "main"))
        XCTAssertFalse(cleared.contains { $0.action == .go })

        _ = try engine.handleMIDI(channel: 1, note: 12, velocity: 127, noteOn: true)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 1, accuracy: 0.01)
        let legacy = try JSONDecoder().decode(HotkeyBinding.self, from: #"{"id":"old","chord":{"key":"a","command":false,"option":false,"shift":false,"control":false},"mode":"press","action":"go","playbackID":"main"}"#.data(using: .utf8)!)
        XCTAssertEqual(legacy.input, .key)
        XCTAssertEqual(legacy.chord.key, "a")
    }

    private func desk() throws -> Engine {
        let type = FixtureType(id: "t", name: "T", modes: [
            FixtureMode(id: "m", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        return try Engine(show: Show(
            name: "Controls",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1)],
            groups: [Group(id: "all", fixtureIDs: ["a"])],
            presets: [Preset(id: "full", fixtureValues: ["a": ["dimmer": CueCell(value: 1)]])],
            cues: [Cue(id: "look", fadeIn: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 1)]])],
            playbacks: [Playback(id: "main", priority: 10, cueIDs: ["look"], moveInBlack: false)],
            midi: [MIDIBinding(channel: 1, note: 12, action: .go, playbackID: "main")]
        ))
    }
}

private extension Engine {
    func snapshotPlayback(_ id: String) -> PlaybackSnapshot? {
        stream.latest?.playbacks.first { $0.id == id }
    }
}
