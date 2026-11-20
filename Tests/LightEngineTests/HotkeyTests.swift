import XCTest
@testable import LightEngine

final class HotkeyTests: XCTestCase {
    func testPressHoldToggleSwapAndLearn() throws {
        let engine = try desk()
        engine.setHotkeys([
            HotkeyBinding(id: "go", chord: HotkeyChord(key: "g"), mode: .press, action: .go, playbackID: "main"),
            HotkeyBinding(id: "flash", chord: HotkeyChord(key: "f"), mode: .hold, action: .flash, playbackID: "side"),
            HotkeyBinding(id: "swap", chord: HotkeyChord(key: "s"), mode: .press, action: .swap, playbackID: "side"),
            HotkeyBinding(id: "black", chord: HotkeyChord(key: "b"), mode: .toggle, action: .blackout),
            HotkeyBinding(id: "master", chord: HotkeyChord(key: "m"), mode: .press, action: .grandMaster, level: 0.25),
        ], locked: false)
        _ = try engine.handleHotkey(HotkeyChord(key: "f"), down: true)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 0.4, accuracy: 0.01)
        _ = try engine.handleHotkey(HotkeyChord(key: "f"), down: false)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 1, 0, accuracy: 0.01)
        _ = try engine.handleHotkey(HotkeyChord(key: "g"), down: true)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 1, accuracy: 0.01)
        _ = try engine.handleHotkey(HotkeyChord(key: "g"), down: false)
        XCTAssertEqual(engine.snapshotPlayback("main")?.cueNumber, 1)
        _ = try engine.handleHotkey(HotkeyChord(key: "s"), down: true)
        XCTAssertEqual(engine.snapshotPlayback("side")?.active, true)
        XCTAssertEqual(engine.snapshotPlayback("main")?.active, false)
        _ = try engine.handleHotkey(HotkeyChord(key: "b"), down: true)
        XCTAssertTrue(engine.blackout)
        _ = try engine.handleHotkey(HotkeyChord(key: "b"), down: true)
        XCTAssertFalse(engine.blackout)
        _ = try engine.handleHotkey(HotkeyChord(key: "m"), down: true)
        XCTAssertEqual(engine.grandMaster, 0.25, accuracy: 0.001)
        engine.learnHotkey(HotkeyLearn(action: .release, mode: .press, playbackID: "side"))
        let learned = try engine.handleHotkey(HotkeyChord(key: "r", command: true), down: true)
        XCTAssertTrue(learned.learned)
        XCTAssertEqual(learned.commands.count, 0)
        XCTAssertEqual(engine.snapshotPlayback("side")?.active, true)
        _ = try engine.handleHotkey(HotkeyChord(key: "r", command: true), down: true)
        XCTAssertEqual(engine.snapshotPlayback("side")?.active, false)
    }

    func testGroupEffectMacroAndLockedLearn() throws {
        let engine = try desk()
        engine.setHotkeys([
            HotkeyBinding(id: "group", chord: HotkeyChord(key: "1"), mode: .press, action: .selectGroup, groupID: "all"),
            HotkeyBinding(id: "fx", chord: HotkeyChord(key: "e"), mode: .hold, action: .effect, effectID: "wave"),
            HotkeyBinding(id: "macro", chord: HotkeyChord(key: "k"), mode: .press, action: .macro, cueID: "caller"),
        ], locked: false)
        _ = try engine.handleHotkey(HotkeyChord(key: "1"), down: true)
        XCTAssertEqual(engine.hotkeyGroupID, "all")
        _ = try engine.handleHotkey(HotkeyChord(key: "e"), down: true)
        XCTAssertGreaterThan(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 0.9)
        _ = try engine.handleHotkey(HotkeyChord(key: "e"), down: false)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 1, 0, accuracy: 0.05)
        _ = try engine.handleHotkey(HotkeyChord(key: "k"), down: true)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? 0, 1, accuracy: 0.01)
        engine.setHotkeys(engine.show.hotkeys, locked: true)
        engine.learnHotkey(HotkeyLearn(action: .go, playbackID: "main"))
        let blocked = try engine.handleHotkey(HotkeyChord(key: "z"), down: true)
        XCTAssertFalse(blocked.learned)
        XCTAssertFalse(engine.show.hotkeys.contains { $0.chord.key == "z" })
    }

    func testConflictsDefaultsAndOldShows() throws {
        let duplicate = HotkeyBinding(id: "a", chord: HotkeyChord(key: "g"), mode: .press, action: .go, playbackID: "main")
        let again = HotkeyBinding(id: "b", chord: HotkeyChord(key: "g"), mode: .press, action: .back, playbackID: "main")
        let quit = HotkeyBinding(id: "q", chord: HotkeyChord(key: "q", command: true), mode: .press, action: .release, playbackID: "main")
        let found = HotkeyMap.conflicts(in: [duplicate, again, quit])
        XCTAssertTrue(found.contains(.duplicate(HotkeyChord(key: "g"))))
        XCTAssertTrue(found.contains(.reserved(HotkeyChord(key: "q", command: true), "Quit")))
        let fallback = HotkeyMap.resolved(show: [], defaults: [duplicate])
        XCTAssertEqual(fallback.map(\.id), ["a"])
        XCTAssertEqual(HotkeyMap.resolved(show: [quit], defaults: [duplicate]).map(\.id), ["q"])
        let show = try JSONDecoder().decode(Show.self, from: #"{"name":"Old","fixtures":[],"cues":[],"playbacks":[]}"#.data(using: .utf8)!)
        XCTAssertTrue(show.hotkeys.isEmpty)
        XCTAssertFalse(show.hotkeysLocked)
        XCTAssertFalse(show.globalHotkeys)
        let stored = try JSONDecoder().decode(HotkeyBinding.self, from: try JSONEncoder().encode(quit))
        XCTAssertEqual(stored.chord, quit.chord)
        XCTAssertEqual(stored.chord.label, "⌘Q")
    }

    private func desk() throws -> Engine {
        let type = FixtureType(id: "t", name: "T", modes: [
            FixtureMode(id: "m", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        return try Engine(show: Show(
            name: "Keys",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1, xMM: 0, yMM: 0, zMM: 0)],
            groups: [Group(id: "all", fixtureIDs: ["a"])],
            cues: [
                Cue(id: "look", fadeIn: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 1)]]),
                Cue(id: "other", fadeIn: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.4)]]),
                Cue(id: "caller", fadeIn: 0, links: [LinkedAction(id: "open", playbackID: "main", cueID: "look", verb: .activate)]),
                Cue(id: "wave-cue", fadeIn: 0, effects: [
                    CueEffect(id: "wave", kind: .linearSweep, speedHz: 0, size: 1, width: 1),
                ]),
            ],
            playbacks: [
                Playback(id: "main", priority: 10, cueIDs: ["look", "other"], moveInBlack: false),
                Playback(id: "side", priority: 20, cueIDs: ["other"], moveInBlack: false),
                Playback(id: "fx", priority: 5, cueIDs: ["wave-cue"], moveInBlack: false),
            ]
        ))
    }
}

private extension Engine {
    func snapshotPlayback(_ id: String) -> PlaybackSnapshot? {
        stream.latest?.playbacks.first { $0.id == id }
    }
}
