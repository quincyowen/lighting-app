import XCTest
@testable import LightEngine

final class ShowTriggerTests: XCTestCase {
    func testMIDIBytesParseNoteCCProgramAndClock() {
        let events = ShowMIDIParser.events([0x90, 60, 100, 60, 0, 0xB0, 7, 64, 0xC0, 3, 0xF8, 0xFA, 0xFC])
        XCTAssertEqual(events, [
            ShowMIDIEvent(channel: 1, body: .note(note: 60, velocity: 100, on: true)),
            ShowMIDIEvent(channel: 1, body: .note(note: 60, velocity: 0, on: false)),
            ShowMIDIEvent(channel: 1, body: .control(controller: 7, value: 64)),
            ShowMIDIEvent(channel: 1, body: .program(3)),
            ShowMIDIEvent(channel: 0, body: .clock),
            ShowMIDIEvent(channel: 0, body: .start),
            ShowMIDIEvent(channel: 0, body: .stop),
        ])
        let running = ShowMIDIParser.events([0x91, 10, 20, 11, 0])
        XCTAssertEqual(running.map(\.body), [
            .note(note: 10, velocity: 20, on: true),
            .note(note: 11, velocity: 0, on: false),
        ])
    }

    func testLearnNoteCCAndProgramWithoutFiringTheFirstMessage() throws {
        let engine = try dimmerEngine()
        engine.learnMIDI(MIDILearn(action: .toggle, playbackID: "btn"))
        try engine.handleMIDI(channel: 2, note: 10, velocity: 0, noteOn: false)
        XCTAssertNotNil(engine.triggers.learning)
        try engine.handleMIDI(channel: 2, note: 10, velocity: 100, noteOn: true)
        XCTAssertNil(engine.triggers.learning)
        XCTAssertFalse(active(engine, "btn"))
        try engine.handleMIDI(channel: 2, note: 10, velocity: 100, noteOn: true)
        XCTAssertTrue(active(engine, "btn"))

        engine.learnMIDI(MIDILearn(action: .go, playbackID: "songs", velocityIsFader: true))
        try engine.handleMIDIControl(channel: 1, controller: 7, value: 100)
        XCTAssertNil(engine.triggers.learning)
        XCTAssertEqual(engine.triggers.midi.last?.controller, 7)
        XCTAssertEqual(engine.triggers.midi.last?.velocityIsFader, true)
        try engine.go("songs")
        try engine.handleMIDIControl(channel: 1, controller: 7, value: 0)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "songs" }?.fader ?? -1, 0, accuracy: 0.0001)
        try engine.handleMIDIControl(channel: 1, controller: 7, value: 127)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "songs" }?.fader ?? -1, 1, accuracy: 0.0001)
        try engine.handleMIDIControl(channel: 1, controller: 7, value: 64)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "songs" }?.fader ?? -1, 64.0 / 127.0, accuracy: 0.0001)

        engine.learnMIDI(MIDILearn(action: .page, livePage: 20))
        try engine.handleProgramChange(channel: 4, program: 3)
        XCTAssertEqual(engine.currentPage, 10)
        XCTAssertEqual(engine.triggers.midi.last?.programChange, true)
        XCTAssertEqual(engine.triggers.midi.last?.note, 3)
        try engine.handleProgramChange(channel: 4, program: 3)
        XCTAssertEqual(engine.currentPage, 20)
    }

    func testOSCPacketsUseTheExistingLightAddressesAndCustomOnes() throws {
        let go = OSC.encode(OSCMessage(address: "/light/cue/intro/go"))
        let decoded = OSC.decode(go)
        XCTAssertEqual(TriggerRouter().commands(for: decoded[0]), [.cueNamed("intro")])
        XCTAssertEqual(
            TriggerRouter().commands(for: OSCMessage(address: "/light/cue/song-3/chorus/go")),
            [.cueNamed("song-3/chorus")]
        )
        XCTAssertEqual(
            TriggerRouter().commands(for: OSCMessage(address: "/light/playback/look/back")),
            [.back("look")]
        )
        XCTAssertEqual(
            TriggerRouter().commands(for: OSCMessage(address: "/light/button/look/fire")),
            [.buttonDown("look")]
        )
        XCTAssertEqual(
            TriggerRouter().commands(for: OSCMessage(address: "/light/button/look/release")),
            [.buttonUp("look")]
        )
        XCTAssertEqual(
            TriggerRouter().commands(for: OSCMessage(address: "/light/playback/look/fader", arguments: [.float(0.25)])),
            [.fader("look", 0.25)]
        )
        XCTAssertEqual(
            TriggerRouter().commands(for: OSCMessage(address: "/light/blackout")),
            [.blackout(true)]
        )

        var custom = OSCTriggerAddresses.standard
        custom.blackout = "/bo"
        custom.buttonFire = "/btn/<id>/down"
        custom.cueBack = "/back/<id>"
        let router = TriggerRouter()
        XCTAssertEqual(router.commands(for: OSCMessage(address: "/bo", arguments: [.int(0)]), addresses: custom), [.blackout(false)])
        XCTAssertEqual(router.commands(for: OSCMessage(address: "/btn/look/down"), addresses: custom), [.buttonDown("look")])
        XCTAssertEqual(router.commands(for: OSCMessage(address: "/back/songs"), addresses: custom), [.back("songs")])
        XCTAssertEqual(router.commands(for: OSCMessage(address: "/light/blackout", arguments: [.int(1)]), addresses: custom), [.blackout(true)])
        XCTAssertEqual(router.commands(for: OSCMessage(address: "/light/button/look/fire"), addresses: custom), [.buttonDown("look")])

        let engine = try dimmerEngine(addresses: custom)
        try engine.handleOSC(OSC.encode(OSCMessage(address: "/bo", arguments: [.int(1)])))
        XCTAssertTrue(engine.blackout)
        try engine.handleOSC(OSC.encode(OSCMessage(address: "/light/cue/intro/go")))
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "songs" }?.cueName, "Intro")
    }

    func testSourceGate() {
        XCTAssertTrue(MIDISourceGate.allows(sourceID: nil, selected: ""))
        XCTAssertTrue(MIDISourceGate.allows(sourceID: "9", selected: "any"))
        XCTAssertFalse(MIDISourceGate.allows(sourceID: nil, selected: "9"))
        XCTAssertTrue(MIDISourceGate.allows(sourceID: "9", selected: "9"))
        XCTAssertFalse(MIDISourceGate.allows(sourceID: "8", selected: "9"))
    }

    func testTempoMathTapClockAndLinkStub() {
        var tap = TapTempoSource(bpm: 120)
        tap.advance(to: 0)
        tap.advance(to: 2)
        XCTAssertEqual(tap.beat, 4, accuracy: 0.0001)
        XCTAssertEqual(tap.tap(at: 2.5), 120, accuracy: 1)
        XCTAssertEqual(TempoSync.effectTime(wall: 2, beat: 4, referenceBPM: 120, synced: true, running: true), 2, accuracy: 0.0001)
        XCTAssertEqual(TempoSync.effectTime(wall: 2, beat: 8, referenceBPM: 120, synced: true, running: true), 4, accuracy: 0.0001)
        XCTAssertEqual(TempoSync.effectTime(wall: 2, beat: 8, referenceBPM: 120, synced: false, running: true), 2, accuracy: 0.0001)
        XCTAssertEqual(TempoSync.chaseSeconds(beats: 4, bpm: 60), 4, accuracy: 0.0001)

        var clock = MIDIClockSource()
        clock.start(at: 0)
        for _ in 0..<24 { clock.pulse(at: 0.5) }
        XCTAssertEqual(clock.bpm, 120, accuracy: 0.01)
        XCTAssertEqual(clock.beat, 1, accuracy: 0.0001)
        XCTAssertTrue(clock.hasTempo)

        var link = LinkTempoSource()
        XCTAssertFalse(LinkTempoSource.sdkVendored)
        XCTAssertFalse(link.isRunning)
        link.set(bpm: 90, beat: 2, running: true)
        XCTAssertEqual(link.bpm, 90)
        XCTAssertEqual(link.beat, 2)
        let clockSource: any TempoSource = clock
        XCTAssertEqual(clockSource.bpm, 120, accuracy: 0.01)
    }

    func testLinkTempoDrivesEffectSpeedAndMIDIClockDrivesAChase() throws {
        let synced = try effectEngine(sync: true)
        synced.setTempoSource(.link)
        synced.setLinkTempo(bpm: 120, beat: 1.2, running: true)
        try synced.go("fx")
        XCTAssertEqual(synced.value(fixture: "a", attribute: "dimmer") ?? -1, 0, accuracy: 0.05)

        let wall = try effectEngine(sync: false)
        wall.time = 0
        try wall.go("fx")
        XCTAssertEqual(wall.value(fixture: "a", attribute: "dimmer") ?? -1, 1, accuracy: 0.05)

        let chase = try chaseEngine()
        chase.time = 0
        chase.ingestMIDI([0xFA])
        chase.time = 1
        for _ in 0..<24 { chase.ingestMIDI([0xF8]) }
        XCTAssertEqual(chase.tapBPM, 60, accuracy: 0.5)
        chase.time = 0
        try chase.startSequence("chase")
        XCTAssertEqual(chase.value(fixture: "a", attribute: "dimmer") ?? -1, 1, accuracy: 0.05)
        chase.time = 4
        chase.tick()
        XCTAssertEqual(chase.value(fixture: "a", attribute: "dimmer") ?? -1, 0.25, accuracy: 0.05)
        chase.time = 6
        chase.tick()
        XCTAssertEqual(chase.value(fixture: "a", attribute: "dimmer") ?? -1, 0.25, accuracy: 0.05)
    }

    func testButtonFeedbackAndControlAPITriggers() throws {
        let engine = try dimmerEngine()
        engine.triggers.setMIDI([MIDIBinding(channel: 1, note: 60, action: .toggle, playbackID: "btn")])
        XCTAssertEqual(engine.midiButtonFeedback(), [[0x90, 60, 0]])
        try engine.handleMIDI(channel: 1, note: 60, velocity: 100, noteOn: true)
        XCTAssertEqual(engine.midiButtonFeedback(), [[0x90, 60, 127]])
        XCTAssertEqual(engine.midiButtonFeedback(), [])

        let listed = try XCTUnwrap(JSONDecoder().decode(
            ControlTriggerList.self,
            from: ControlRouter.handle(ControlRequest(method: "GET", path: "/api/v1/triggers"), engine: engine).body
        ))
        XCTAssertEqual(listed.midi.count, 1)
        XCTAssertEqual(listed.osc, .standard)
        XCTAssertFalse(listed.linkAvailable)
        XCTAssertEqual(listed.tempoSource, "tap")

        let tapped = ControlRouter.handle(
            ControlRequest(method: "POST", path: "/api/v1/tempo", body: Data(#"{"source":"link","bpm":100,"beat":2,"sync":true}"#.utf8)),
            engine: engine
        )
        XCTAssertEqual(tapped.status, 200)
        XCTAssertEqual(engine.tempo.kind, .link)
        XCTAssertEqual(engine.tempo.link.bpm, 100, accuracy: 0.01)
        XCTAssertTrue(engine.syncTempo)
        XCTAssertTrue(ControlRouter.endpoints.contains("GET /api/v1/triggers"))
        XCTAssertEqual(OSCTriggerAddresses.directory.count, 6)
    }

    private func active(_ engine: Engine, _ id: String) -> Bool {
        engine.stream.latest?.playbacks.first { $0.id == id }?.active == true
    }

    private func dimmerEngine(addresses: OSCTriggerAddresses = .standard) throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        var show = Show(
            name: "Trig",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [
                Cue(id: "intro", name: "Intro", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 1)]]),
                Cue(id: "c2", name: "Two", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.4)]]),
            ],
            playbacks: [
                Playback(id: "songs", name: "Songs", priority: 5, cueIDs: ["intro", "c2"], moveInBlack: false, button: .go),
                Playback(id: "btn", name: "Button", priority: 6, cueIDs: ["intro"], moveInBlack: false, button: .toggle),
            ],
            pages: [
                Page(id: 10, name: "Main", playbackIDs: ["songs", "btn"]),
                Page(id: 20, name: "Other", playbackIDs: ["btn"]),
            ]
        )
        show.settings.oscTriggers = addresses
        return try Engine(show: show)
    }

    private func effectEngine(sync: Bool) throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let effect = CueEffect(id: "strobe", kind: .dimmerStrobe, speedHz: 1, size: 1)
        var show = Show(
            name: "FX",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [Cue(id: "c", name: "C", fadeIn: 0, fadeOut: 0, effects: [effect])],
            playbacks: [Playback(id: "fx", name: "FX", priority: 5, cueIDs: ["c"], moveInBlack: false)]
        )
        show.settings.syncTempo = sync
        return try Engine(show: show)
    }

    private func chaseEngine() throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let show = Show(
            name: "Chase",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            presets: [
                Preset(id: "one", fixtureValues: ["a": ["dimmer": CueCell(value: 1)]], exclusiveGroup: "looks", live: true),
                Preset(id: "two", fixtureValues: ["a": ["dimmer": CueCell(value: 0.25)]], exclusiveGroup: "looks", live: true),
            ],
            cues: [Cue(id: "idle", fadeIn: 0)],
            playbacks: [Playback(id: "go", priority: 1, cueIDs: ["idle"], moveInBlack: false)],
            sequences: [Sequence(id: "chase", steps: [
                SequenceStep(presetID: "one", hold: 4),
                SequenceStep(presetID: "two", hold: 4),
            ], timing: .beats)]
        )
        return try Engine(show: show)
    }
}
