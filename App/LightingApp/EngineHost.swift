import Foundation
import QuartzCore
import LightEngine

/// Owns the engine and ticks it off the main thread at the show's refresh rate.
final class EngineHost {
    struct Frame: Equatable {
        var snapshot: EngineSnapshot?
        var looks: [String: FixtureLook]
        var stack: [StackRow]
        var midi: [MIDIBinding]
        var learning: String?
        var outputError: String?
        var programmerOn: Bool
        var rendered: RenderedFrame
        var dmxUniverses: [Int: [UInt8]]
    }

    private let queue = DispatchQueue(label: "app.lighting.engine")
    private var engine: Engine
    private var show: Show
    private var output: RoutingOutput
    private var origin: TimeInterval
    private var programmer: [FixtureAttribute: Double] = [:]
    private var timer: DispatchSourceTimer?
    private var spatialPreview: CueEffect?
    private var fallbackHotkeys: [HotkeyBinding] = []
    private var onControlPush: ((Data) -> Void)?
    private var lastControlState: Data?
    var onFrame: ((Frame) -> Void)?
    private var onMIDIFeedback: (([[UInt8]]) -> Void)?

    init(show: Show) throws {
        let output = OutputFactory.make(for: show)
        let engine = try Engine(show: show, output: output)
        self.show = show
        self.output = output
        self.engine = engine
        self.origin = CACurrentMediaTime()
        try engine.start()
        startClock()
    }

    deinit {
        timer?.cancel()
        mcpHTTP?.stop()
        output.close()
    }

    private var mcpHTTP: MCPHTTPServer?
    private var showFilePath: String?

    /// Path import_cues writes. Called when the operator saves or opens a show.
    func setShowFilePath(_ path: String?) {
        queue.sync { showFilePath = path }
    }

    /// Streamable HTTP on localhost so a client can drive this running show. Returns the bound port.
    func startLocalMCP(port: Int = MCPHTTPServer.defaultPort) -> Int? {
        if let mcpHTTP { return mcpHTTP.port }
        let mcp = MCPServer(
            name: "lighting",
            version: "0.1",
            tools: MCPToolRegistry.listedTools(readOnly: false),
            instructions: MCPToolRegistry.instructions
        ) { [weak self] name, args in
            guard let self else { return .fail("Show closed") }
            return self.queue.sync {
                MCPToolRegistry.showPath = self.showFilePath
                return MCPToolRegistry.call(self.engine, name: name, args: args)
            }
        }
        if let http = try? MCPHTTPServer.start(server: mcp, port: port) {
            mcpHTTP = http
            return http.port
        }
        if port != 0, let http = try? MCPHTTPServer.start(server: mcp, port: 0) {
            mcpHTTP = http
            return http.port
        }
        return nil
    }

    func currentFrame() -> Frame {
        queue.sync { makeFrame() }
    }

    func install(_ show: Show) throws {
        try queue.sync {
            try installLocked(show)
        }
    }

    func setHotkeyFallback(_ bindings: [HotkeyBinding]) {
        queue.sync { fallbackHotkeys = bindings }
    }

    func setHotkeys(_ bindings: [HotkeyBinding], locked: Bool) {
        queue.sync { engine.setHotkeys(bindings, locked: locked) }
    }

    func learnHotkey(_ request: HotkeyLearn) {
        queue.sync { engine.learnHotkey(request) }
    }

    func cancelHotkeyLearn() {
        queue.sync { engine.cancelHotkeyLearn() }
    }

    func handleHotkey(_ chord: HotkeyChord, down: Bool) throws -> Engine.HotkeyEventResult {
        try queue.sync { try engine.handleHotkey(chord, down: down) }
    }

    func setSpatialPreview(_ effect: CueEffect?) {
        queue.sync {
            spatialPreview = effect
            engine.setSpatialPreview(effect)
        }
    }

    func command(_ body: (Engine) throws -> Void) rethrows {
        try queue.sync { try body(engine) }
    }

    func control(_ request: ControlRequest) -> ControlResponse {
        queue.sync { ControlRouter.handle(request, engine: engine) }
    }

    func setControlPush(_ body: ((Data) -> Void)?) {
        queue.sync { onControlPush = body }
    }

    func setMIDIFeedback(_ body: (([[UInt8]]) -> Void)?) {
        queue.sync { onMIDIFeedback = body }
    }

    func level(fixture: String, attribute: String) -> Double? {
        queue.sync {
            if let programmed = programmer[FixtureAttribute(fixture: fixture, attribute: attribute)], engine.programmerEnabled {
                return programmed
            }
            return engine.value(fixture: fixture, attribute: attribute)
        }
    }

    func owner(fixture: String, attribute: String) -> String? {
        queue.sync { engine.controllingPlayback(fixture: fixture, attribute: attribute) }
    }

    func setProgrammer(fixtures: Set<String>, attribute: String, value: Double) {
        queue.sync {
            let clamped = min(1, max(0, value))
            var touched = false
            for id in fixtures {
                let key = FixtureAttribute(fixture: id, attribute: attribute)
                do {
                    try engine.setProgrammer(fixture: id, attribute: attribute, value: clamped)
                    programmer[key] = clamped
                    touched = true
                } catch {
                    continue
                }
            }
            if touched { engine.setProgrammerEnabled(true) }
        }
    }

    func clearProgrammer(fixture: String, attribute: String) {
        queue.sync {
            programmer.removeValue(forKey: FixtureAttribute(fixture: fixture, attribute: attribute))
            engine.clearProgrammer(fixture: fixture, attribute: attribute)
        }
    }

    func setGroupMaster(_ id: String, _ value: Double) {
        queue.sync { engine.setGroupMaster(id, value) }
    }

    func setFrameLevel(_ id: String, _ value: Double) {
        queue.sync { engine.setFrameLevel(id, value) }
    }

    func programmerDefined(_ attribute: String, fixtures: Set<String>) -> Int {
        queue.sync {
            fixtures.filter { programmer[FixtureAttribute(fixture: $0, attribute: attribute)] != nil }.count
        }
    }

    func clearProgrammer() {
        queue.sync {
            programmer.removeAll()
            engine.clearProgrammer()
            engine.setProgrammerEnabled(false)
        }
    }

    func activatePalette(_ id: String) {
        queue.sync { try? engine.activatePalette(id) }
    }

    func startSequence(_ id: String) {
        queue.sync { try? engine.startSequence(id) }
    }

    func stopSequence(_ id: String) {
        queue.sync { try? engine.stopSequence(id) }
    }

    func paletteIsActive(_ id: String) -> Bool {
        queue.sync { engine.paletteIsActive(id) }
    }

    func activePaletteIDs() -> Set<String> {
        queue.sync { Set(engine.activePaletteIDs()) }
    }

    func overrideValue(fixture: String, attribute: String) -> Double? {
        queue.sync { programmer[FixtureAttribute(fixture: fixture, attribute: attribute)] }
    }

    func setFader(_ id: String, _ value: Double) {
        queue.sync { try? engine.setFader(id, value) }
    }

    func setMIDI(_ bindings: [MIDIBinding]) {
        queue.sync { engine.triggers.setMIDI(bindings) }
    }

    func learn(_ request: MIDILearn) {
        queue.sync { engine.learnMIDI(request) }
    }

    func cancelLearn() {
        queue.sync { engine.triggers.cancelLearn() }
    }

    func handleMIDI(channel: Int, note: Int, velocity: Int, noteOn: Bool) -> Engine.HotkeyEventResult? {
        queue.sync { try? engine.handleMIDI(channel: channel, note: note, velocity: velocity, noteOn: noteOn) }
    }

    func handleProgramChange(channel: Int, program: Int) {
        let frame: Frame? = queue.sync {
            try? engine.handleProgramChange(channel: channel, program: program)
            return makeFrame()
        }
        if let frame {
            DispatchQueue.main.async { self.onFrame?(frame) }
        }
    }

    func handleMIDIControl(channel: Int, controller: Int, value: Int) -> Engine.HotkeyEventResult? {
        queue.sync { try? engine.handleMIDIControl(channel: channel, controller: controller, value: value) }
    }

    func handleOSC(_ data: Data) -> Engine.HotkeyEventResult? {
        queue.sync { try? engine.handleOSC(data) }
    }

    func programmerSnapshot() -> [String: [String: Double]] {
        queue.sync { engine.programmerSnapshot() }
    }

    func pasteProgrammer(_ values: [String: [String: Double]], onto fixtures: [String]) {
        queue.sync { engine.pasteProgrammer(values, onto: fixtures) }
    }

    func clearControls(_ request: HotkeyLearn) -> [HotkeyBinding] {
        queue.sync { engine.clearControls(request) }
    }

    func advance(by seconds: Double) {
        queue.sync {
            engine.time += seconds
            origin = CACurrentMediaTime() - engine.time
            engine.tick()
        }
    }

    func outputUniverses() -> [Int: [UInt8]] {
        queue.sync { output.capturedUniverses }
    }

    func primeOverlay() {
        queue.sync {
            try? engine.go("overlay")
            engine.time += 4
            origin = CACurrentMediaTime() - engine.time
            engine.tick()
        }
    }

    /// Writes programmer values, or the current output when the programmer is empty, into one cue.
    func store(selection: Set<String>, cueID: String, into show: Show) throws -> Show {
        try queue.sync {
            var show = show
            guard let cueIndex = show.cues.firstIndex(where: { $0.id == cueID }) else {
                throw LightError("Select a cue before storing")
            }
            let chosen = selection.isEmpty ? Set(show.fixtures.map(\.id)) : selection
            let programmed = programmer.filter { chosen.contains($0.key.fixture) }
            if programmed.isEmpty {
                for fixture in show.fixtures where chosen.contains(fixture.id) {
                    for channel in FixtureMath.channels(of: fixture, in: show) where !channel.gap {
                        guard let value = engine.value(fixture: fixture.id, attribute: channel.attribute) else { continue }
                        show.cues[cueIndex].fixtureValues[fixture.id, default: [:]][channel.attribute] = CueCell(value: value)
                    }
                }
            } else {
                for (key, value) in programmed {
                    show.cues[cueIndex].fixtureValues[key.fixture, default: [:]][key.attribute] = CueCell(value: value)
                    programmer.removeValue(forKey: key)
                }
                if programmer.isEmpty {
                    engine.clearProgrammer()
                    engine.setProgrammerEnabled(false)
                }
            }
            try installLocked(show)
            return self.show
        }
    }

    private func installLocked(_ show: Show) throws {
        let snapshot = engine.stream.latest
        let time = engine.time
        let master = engine.grandMaster
        let blackout = engine.blackout
        let page = engine.currentPage
        let programmed = programmer
        let programmerOn = engine.programmerEnabled
        let midi = engine.triggers.midi
        let learning = engine.triggers.learning
        let output = OutputFactory.make(for: show)
        let engine = try Engine(show: show, output: output)
        engine.time = time
        if let page { try? engine.setPage(page) }
        engine.triggers.setMIDI(midi)
        if let learning { engine.learnMIDI(learning) }
        if let snapshot {
            for playback in snapshot.playbacks {
                try? engine.setFader(playback.id, playback.fader)
                if playback.active && !playback.releasing, let number = playback.cueNumber {
                    try? engine.goto(playback.id, cue: number, links: false)
                }
            }
        }
        // Restored cues would otherwise restart their fades. Jump past them.
        engine.time = time + 3600
        for (key, value) in programmed {
            try? engine.setProgrammer(fixture: key.fixture, attribute: key.attribute, value: value)
        }
        engine.setProgrammerEnabled(programmerOn && !programmed.isEmpty)
        engine.setGrandMaster(master)
        engine.setBlackout(blackout)
        engine.setSpatialPreview(spatialPreview)
        engine.setHotkeys(show.hotkeys.isEmpty ? fallbackHotkeys : show.hotkeys, locked: show.hotkeysLocked)
        self.output.close()
        self.output = output
        self.engine = engine
        self.show = show
        self.programmer = programmed
        origin = CACurrentMediaTime() - engine.time
        reschedule()
    }

    private func startClock() {
        let timer = DispatchSource.makeTimerSource(queue: queue)
        self.timer = timer
        timer.setEventHandler { [weak self] in
            self?.tickOnQueue()
        }
        reschedule()
        timer.resume()
    }

    private func reschedule() {
        let hz = max(1, show.settings.refreshHz)
        let interval = 1.0 / hz
        timer?.schedule(deadline: .now() + interval, repeating: interval, leeway: .milliseconds(1))
    }

    private func tickOnQueue() {
        engine.time = CACurrentMediaTime() - origin
        engine.tick()
        let feedback = engine.midiButtonFeedback()
        if !feedback.isEmpty { onMIDIFeedback?(feedback) }
        let event = ControlRouter.stateEnvelope(engine)
        if event != lastControlState {
            lastControlState = event
            onControlPush?(event)
        }
        let frame = makeFrame()
        let callback = onFrame
        DispatchQueue.main.async { callback?(frame) }
    }

    private func makeFrame() -> Frame {
        Frame(
            snapshot: engine.stream.latest,
            looks: looks(),
            stack: stack(),
            midi: engine.triggers.midi,
            learning: learningText(),
            outputError: output.lastError,
            programmerOn: engine.programmerEnabled,
            rendered: engine.rendered ?? .empty,
            dmxUniverses: output.capturedUniverses
        )
    }

    private func learningText() -> String? {
        guard let pending = engine.triggers.learning else { return nil }
        let target = pending.playbackID ?? pending.cueName ?? pending.action.rawValue
        return "MIDI learn \(pending.action.rawValue) for \(target). Send a note, CC, or program change."
    }

    private func looks() -> [String: FixtureLook] {
        var result: [String: FixtureLook] = [:]
        for fixture in show.fixtures {
            let channels = FixtureMath.channels(of: fixture, in: show)
            func value(_ attribute: String) -> Double {
                engine.value(fixture: fixture.id, attribute: attribute) ?? 0
            }
            let colorChannels = channels.filter { $0.kind == .color && !$0.gap }
            let tungsten = colorChannels.isEmpty
            let redChannel = FixtureMath.channel(fixture, show: show, kind: .color, names: ["red"], fallback: false)
            let greenChannel = FixtureMath.channel(fixture, show: show, kind: .color, names: ["green"], fallback: false)
            let blueChannel = FixtureMath.channel(fixture, show: show, kind: .color, names: ["blue"], fallback: false)
            let whiteChannel = FixtureMath.channel(fixture, show: show, kind: .color, names: ["white"], fallback: false)
            var red = tungsten ? 1.0 : (redChannel.map { value($0.attribute) } ?? 0)
            var green = tungsten ? 0.78 : (greenChannel.map { value($0.attribute) } ?? 0)
            var blue = tungsten ? 0.35 : (blueChannel.map { value($0.attribute) } ?? 0)
            if let whiteChannel {
                let white = value(whiteChannel.attribute)
                red = min(1, red + white)
                green = min(1, green + white)
                blue = min(1, blue + white)
            }
            let dimmerChannel = FixtureMath.channel(fixture, show: show, kind: .intensity, names: ["dimmer", "intensity"])
            let dimmer = dimmerChannel.map { value($0.attribute) } ?? 0
            let pan = FixtureMath.channel(fixture, show: show, kind: .position, names: ["pan"], fallback: false).map { value($0.attribute) } ?? 0.5
            let tilt = FixtureMath.channel(fixture, show: show, kind: .position, names: ["tilt"], fallback: false).map { value($0.attribute) } ?? 0.5
            let outlineAttribute = dimmerChannel?.attribute ?? redChannel?.attribute ?? channels.first(where: { !$0.gap })?.attribute
            let outline = outlineAttribute.flatMap { engine.controllingPlayback(fixture: fixture.id, attribute: $0) }
            result[fixture.id] = FixtureLook(red: red, green: green, blue: blue, dimmer: dimmer, pan: pan, tilt: tilt, outline: outline)
        }
        return result
    }

    private func stack() -> [StackRow] {
        let snapshot = engine.stream.latest
        var counts: [String: Int] = [:]
        for look in looks().values {
            if let outline = look.outline { counts[outline, default: 0] += 1 }
        }
        let playbacks = snapshot?.playbacks ?? []
        let active = playbacks.filter { $0.active && !$0.releasing }
        var rows: [StackRow] = []
        if engine.programmerEnabled {
            rows.append(StackRow(
                id: Engine.programmerOwnerID,
                name: "Programmer",
                priority: 1_000_000,
                priorityLabel: "PGM",
                state: "Active",
                detail: "Live edit sits above every playback",
                ownerKey: Engine.programmerOwnerID
            ))
        }
        let sorted = playbacks.sorted { lhs, rhs in
            if lhs.priority != rhs.priority { return lhs.priority > rhs.priority }
            return lhs.name < rhs.name
        }
        for playback in sorted {
            let owns = counts[playback.id, default: 0]
            let higher = active.contains { $0.id != playback.id && $0.priority > playback.priority }
            let state: String
            if !playback.active {
                state = "Off"
            } else if playback.releasing {
                state = "Releasing"
            } else if owns == 0 && higher {
                state = "Overridden"
            } else if higher {
                state = "Partial"
            } else {
                state = "Active"
            }
            let cue = playback.cueName ?? "No cue"
            let number = playback.cueNumber.map { "Cue \($0)" } ?? "Idle"
            let progress = Int((playback.fadeProgress * 100).rounded())
            rows.append(StackRow(
                id: playback.id,
                name: playback.name,
                priority: playback.priority,
                priorityLabel: "\(playback.priority)",
                state: state,
                detail: "\(number) · \(cue) · \(progress)%",
                ownerKey: playback.id
            ))
        }
        return rows
    }
}
