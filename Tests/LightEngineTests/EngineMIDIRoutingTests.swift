import XCTest
@testable import LightEngine

final class EngineMIDIRoutingTests: XCTestCase {
    private func engine(liveTriggers: Bool, bindings: [MIDIBinding] = []) throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        var show = Show(
            name: "Routing",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [
                Cue(id: "c1", name: "One", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.2)]]),
                Cue(id: "c2", name: "Two", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.5)]]),
                Cue(id: "c3", name: "Three", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.9)]]),
            ],
            playbacks: [
                Playback(id: "list", name: "List", priority: 5, cueIDs: ["c1", "c2"], moveInBlack: false),
                Playback(id: "btn", name: "Button", priority: 6, cueIDs: ["c3"], moveInBlack: false),
            ],
            pages: [
                Page(id: 10, name: "Main", playbackIDs: ["list", "btn"], frames: [
                    LiveFrame(id: "f", title: "Worship", kind: "frame", x: 0, y: 0, width: 300, height: 80),
                    LiveFrame(id: "tb", title: "Button", playbackID: "btn", x: 200, y: 20, width: 80, height: 36, section: "Worship"),
                    LiveFrame(id: "tl", title: "List", playbackID: "list", x: 0, y: 20, width: 80, height: 36, section: "Worship"),
                ]),
                Page(id: 20, name: "Other", playbackIDs: []),
            ]
        )
        show.settings.liveTriggerScheme = liveTriggers
        show.midi = bindings
        return try Engine(show: show)
    }

    private func active(_ e: Engine, _ id: String) -> Bool {
        e.stream.latest?.playbacks.first { $0.id == id }?.active == true
    }

    func testLiveTriggerNotesFlashButtonsAndActivateLists() throws {
        let e = try engine(liveTriggers: true)
        try e.handleMIDI(channel: 16, note: 1, velocity: 100, noteOn: true)
        XCTAssertTrue(active(e, "btn"))
        try e.handleMIDI(channel: 16, note: 1, velocity: 0, noteOn: false)
        XCTAssertFalse(active(e, "btn"))
        try e.handleMIDI(channel: 16, note: 0, velocity: 100, noteOn: true)
        try e.handleMIDI(channel: 16, note: 0, velocity: 0, noteOn: false)
        XCTAssertTrue(active(e, "list"))
        try e.handleProgramChange(channel: 16, program: 1)
        XCTAssertEqual(e.currentPage, 20)
    }

    func testLiveTriggersOffOrOtherChannelDoNothing() throws {
        let off = try engine(liveTriggers: false)
        try off.handleMIDI(channel: 16, note: 1, velocity: 100, noteOn: true)
        try off.handleProgramChange(channel: 16, program: 1)
        XCTAssertFalse(active(off, "btn"))
        XCTAssertEqual(off.currentPage, 10)
        let on = try engine(liveTriggers: true)
        try on.handleMIDI(channel: 1, note: 1, velocity: 100, noteOn: true)
        XCTAssertFalse(active(on, "btn"))
    }

    func testExplicitBindingWinsOverLiveTriggerScheme() throws {
        let e = try engine(liveTriggers: true, bindings: [MIDIBinding(channel: 16, note: 1, action: .go, playbackID: "list")])
        try e.handleMIDI(channel: 16, note: 1, velocity: 100, noteOn: true)
        XCTAssertTrue(active(e, "list"))
        XCTAssertFalse(active(e, "btn"))
    }

    private func msc(_ dev: UInt8, _ cmd: UInt8, _ data: [UInt8] = []) -> [UInt8] {
        [0xF0, 0x7F, dev, 0x02, 0x01, cmd] + data + [0xF7]
    }

    func testMSCGoStopAndAllOff() throws {
        let e = try engine(liveTriggers: false)
        let ascii = { (s: String) in Array(s.utf8) }
        XCTAssertEqual(try e.handleSysEx(msc(1, 0x01, ascii("2") + [0] + ascii("1"))), [.gotoCue(playback: "list", number: 2)])
        XCTAssertTrue(active(e, "list"))
        XCTAssertEqual(e.value(fixture: "a", attribute: "dimmer") ?? -1, 0.5, accuracy: 0.01)
        XCTAssertEqual(try e.handleSysEx(msc(1, 0x01, ascii("1") + [0] + ascii("btn"))), [.gotoCue(playback: "btn", number: 1)])
        XCTAssertEqual(try e.handleSysEx(msc(5, 0x08)), [])
        XCTAssertTrue(active(e, "btn"))
        XCTAssertEqual(try e.handleSysEx(msc(0x7F, 0x02, ascii("1") + [0] + ascii("btn"))), [.release("btn")])
        XCTAssertEqual(try e.handleSysEx(msc(1, 0x08)), [.release("list")])
        XCTAssertEqual(try e.handleSysEx([0x90, 1, 2]), [])
    }

    func testFrameStepUsesReadingOrderAndWraps() throws {
        let e = try engine(liveTriggers: false)
        try e.stepFrame("Worship", forward: true)
        XCTAssertTrue(active(e, "list"))
        try e.deactivateFrame("Worship")
        XCTAssertFalse(active(e, "list"))
        try e.stepFrame("Worship", forward: false)
        XCTAssertTrue(active(e, "btn"))
        try e.stepFrame("Nope", forward: true)
        try e.deactivateFrame("Worship")
        XCTAssertFalse(active(e, "btn"))
        XCTAssertFalse(active(e, "list"))
    }
}
