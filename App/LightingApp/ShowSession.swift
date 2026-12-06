import AppKit
import SwiftUI
import UniformTypeIdentifiers
import LightEngine

struct ProfileLeaveQuestion: Identifiable, Equatable {
    var sourceID: String
    var sourceName: String
    var copyID: String
    var copyName: String
    var count: Int
    var id: String { copyID }
}

enum LaunchFlags {
    static var editLive = false
    static var dropPreset = false
}

enum ConsoleMode: String {
    case design
    case live
}

@MainActor
final class ShowSession: ObservableObject {
    @Published var show: Show
    @Published var mode: ConsoleMode = .design
    @Published var locked: Bool
    @Published var snapshot: EngineSnapshot?
    @Published var looks: [String: FixtureLook] = [:]
    @Published var rendered = RenderedFrame.empty
    /// Paint currently being sent to the rig, in the same 0...1 stage space as the visualizer.
    @Published var effectPadPreview: EffectPadPreview?
    @Published var dmxUniverses: [Int: [UInt8]] = [:]
    @Published var stack: [StackRow] = []
    @Published var selectedFixtureIDs: Set<String> = []
    @Published var selectedPlaybackID: String?
    @Published var selectedCueID: String?
    @Published var previewingEffectID: String?
    @Published var showHotkeyMap = false
    @Published var showAssignControl = false
    @Published var assignRequest: HotkeyLearn?
    @Published var hotkeyLearnText: String?
    @Published var globalHotkeyDefaults: [HotkeyBinding] = []
    @Published var status = "Loopback"
    @Published var learningText: String?
    @Published var alertText: String?
    @Published var showUnlock = false
    @Published var fileLabel = "Unsaved"
    @Published var programmerOn = false
    @Published var userProfiles: [FixtureType] = []
    @Published var profileLeaveQuestion: ProfileLeaveQuestion?
    @Published var profileLeaveTitle = ""
    @Published var editingPresetID: String?
    @Published var profileFlagPrompt: String?
    @Published var profileUpdateUndo: ProfileUpdatePlan?
    @Published var applyModes: [String: ApplyMode] = [:]
    var profileLeaveChoice: Bool?
    var profileFlagChoice: Bool?
    private var pendingProfileUpdate: ProfileUpdatePlan?
    private var settledProfileCopies: Set<String> = []
    @Published var midiSources = 0
    @Published var midiSourceChoices: [MIDISourceChoice] = []
    @Published var oscStatus = "OSC off"
    @Published var mcpStatus = ""
    @Published var controlStatus = "Control off"

    let persist: Bool
    let exportDirectory: URL?
    private let host: EngineHost
    private var lastGood: Show
    private var fileURL: URL? {
        didSet { refreshMCPShowPath() }
    }
    private var saveItem: DispatchWorkItem?
    private var rebuildItem: DispatchWorkItem?
    private let midi = MIDIInput()
    private let midiOut = MIDIOutput()
    private let osc = OSCListener()
    private var control: ControlServer?
    @Published private(set) var history = UndoHistory<Show>(limit: 30)
    var canUndo: Bool { history.canUndo }
    var canRedo: Bool { history.canRedo }
    private var applyingHistory = false
    private var programmerClipboard: [String: [String: Double]] = [:]
    nonisolated(unsafe) private var localHotkeyMonitor: Any?
    nonisolated(unsafe) private var globalHotkeyMonitor: Any?
    private var oscPort: Int
    private static let lastPathKey = "lighting.lastShowPath"
    private static let lockKey = "lighting.locked"

    convenience init() {
        let arguments = CommandLine.arguments
        LaunchFlags.editLive = LaunchArgs.has(arguments, "-LightingEdit")
        LaunchFlags.dropPreset = LaunchArgs.has(arguments, "-LightingDrop")
        let export = Self.flagDirectory(arguments, name: "-export-screenshots")
        if let open = Self.flagValue(arguments, name: "-LightingOpen"),
           let data = try? Data(contentsOf: URL(fileURLWithPath: open)),
           case .show(let imported, _) = try? ShowImport.importData(data, filename: URL(fileURLWithPath: open).lastPathComponent) {
            self.init(
                show: imported,
                services: true,
                persist: false,
                locked: false,
                fileURL: nil,
                prime: true,
                exportDirectory: export,
                startLive: true
            )
            return
        }
        if LaunchArgs.has(arguments, "-LightingSample") {
            self.init(
                show: ShowFile.loadSample(),
                services: true,
                persist: false,
                locked: false,
                fileURL: nil,
                prime: true,
                exportDirectory: export,
                startLive: LaunchArgs.has(arguments, "-LightingLive")
            )
            return
        }
        if let path = UserDefaults.standard.string(forKey: Self.lastPathKey) {
            let url = URL(fileURLWithPath: path)
            if let show = try? Show.load(from: url) {
                self.init(
                    show: show,
                    services: true,
                    persist: true,
                    locked: UserDefaults.standard.bool(forKey: Self.lockKey),
                    fileURL: url,
                    prime: false,
                    exportDirectory: export,
                    startLive: false
                )
                return
            }
        }
        self.init(
            show: ShowFile.loadSample(),
            services: true,
            persist: true,
            locked: UserDefaults.standard.bool(forKey: Self.lockKey),
            fileURL: nil,
            prime: false,
            exportDirectory: export,
            startLive: false
        )
    }

    init(show: Show, services: Bool, persist: Bool, locked: Bool, fileURL: URL?, prime: Bool, exportDirectory: URL?, startLive: Bool = false) {
        var working = show
        let host: EngineHost
        do {
            host = try EngineHost(show: working)
        } catch {
            working.settings.outputProtocol = .loopback
            working.settings.sacnMulticast = false
            host = try! EngineHost(show: working)
        }
        self.host = host
        self.show = working
        self.lastGood = working
        self.persist = persist
        self.locked = locked
        self.fileURL = fileURL
        self.exportDirectory = exportDirectory
        self.oscPort = working.settings.oscPort
        self.fileLabel = fileURL?.lastPathComponent ?? "Unsaved"
        self.mode = startLive ? .live : .design
        self.status = Self.outputSummary(working)
        selectDefaults()
        userProfiles = Self.loadProfiles()
        host.onFrame = { [weak self] frame in
            self?.apply(frame)
        }
        if prime { host.primeOverlay() }
        apply(host.currentFrame())
        guard services else { return }
        midi.onEvent = { [weak self] channel, note, velocity, noteOn in
            Task { @MainActor in
                guard let result = self?.host.handleMIDI(channel: channel, note: note, velocity: velocity, noteOn: noteOn) else { return }
                self?.acceptControl(result)
            }
        }
        midi.onProgram = { [weak self] channel, program in
            Task { @MainActor in
                self?.host.handleProgramChange(channel: channel, program: program)
            }
        }
        midi.onSysEx = { [weak self] bytes in
            Task { @MainActor in
                self?.perform { _ = try? $0.handleSysEx(bytes) }
            }
        }
        midi.onControl = { [weak self] channel, controller, value in
            Task { @MainActor in
                guard let result = self?.host.handleMIDIControl(channel: channel, controller: controller, value: value) else { return }
                self?.acceptControl(result)
            }
        }
        midi.onSourcesChanged = { [weak self] count in
            Task { @MainActor in self?.midiSources = count }
        }
        midi.onSourceList = { [weak self] list in
            Task { @MainActor in self?.midiSourceChoices = list }
        }
        midi.selectedSource = working.settings.midiInputSource
        midi.start()
        midiSources = midi.sourceCount
        midiSourceChoices = midi.sources
        midiOut.start()
        host.setMIDIFeedback { [weak self] packets in
            Task { @MainActor in
                guard let self, self.show.settings.midiButtonFeedback else { return }
                self.midiOut.send(packets)
            }
        }
        osc.onPacket = { [weak self] data in
            Task { @MainActor in
                guard let result = self?.host.handleOSC(data) else { return }
                self?.acceptControl(result)
            }
        }
        osc.onState = { [weak self] text in
            Task { @MainActor in self?.oscStatus = text }
        }
        osc.start(port: working.settings.oscPort)
        globalHotkeyDefaults = HotkeyStore.load()
        if working.hotkeys.isEmpty {
            host.setHotkeyFallback(globalHotkeyDefaults)
            host.setHotkeys(globalHotkeyDefaults, locked: working.hotkeysLocked)
        }
        startControl()
        startHotkeyMonitor()
        refreshMCPShowPath()
        if let port = host.startLocalMCP() {
            mcpStatus = "MCP http://127.0.0.1:\(port)/mcp"
        } else {
            mcpStatus = "MCP off"
        }
    }

    private func refreshMCPShowPath() {
        if let fileURL {
            host.setShowFilePath(fileURL.path)
        } else if persist {
            host.setShowFilePath(ShowFile.autosaveURL.path)
        } else {
            host.setShowFilePath(nil)
        }
    }

    deinit {
        midi.stop()
        midiOut.stop()
        osc.stop()
        host.setControlPush(nil)
        control?.stop()
        stopHotkeyMonitor()
    }

    private func startControl() {
        let engineHost = host
        let server = ControlServer(port: ControlServer.defaultPort) { [weak engineHost] request in
            guard let engineHost else {
                return ControlResponse(status: 503, body: Data("{\"ok\":false,\"error\":\"stopped\"}".utf8))
            }
            return engineHost.control(request)
        }
        do {
            try server.start()
            control = server
            controlStatus = "Control http://127.0.0.1:\(server.port)"
            host.setControlPush { [weak server] event in
                server?.publish(event)
            }
        } catch {
            controlStatus = "Control failed on 127.0.0.1:\(ControlServer.defaultPort)"
        }
    }

    var activeHotkeys: [HotkeyBinding] {
        HotkeyMap.resolved(show: show.hotkeys, defaults: globalHotkeyDefaults)
    }

    var canEditHotkeys: Bool { !locked && !show.hotkeysLocked }

    var hotkeyConflicts: [HotkeyConflict] { HotkeyMap.conflicts(in: activeHotkeys) }

    func restartHotkeyMonitor() {
        stopHotkeyMonitor()
        startHotkeyMonitor()
    }

    private nonisolated func startHotkeyMonitor() {
        localHotkeyMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .keyUp]) { [weak self] event in
            guard let self else { return event }
            let swallow = MainActor.assumeIsolated { self.takeHotkey(event, global: false) }
            return swallow ? nil : event
        }
        let globalOn = MainActor.assumeIsolated { show.globalHotkeys && HotkeyAccess.trusted }
        if globalOn {
            globalHotkeyMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.keyDown, .keyUp]) { [weak self] event in
                MainActor.assumeIsolated { _ = self?.takeHotkey(event, global: true) }
            }
        }
    }

    private nonisolated func stopHotkeyMonitor() {
        if let localHotkeyMonitor { NSEvent.removeMonitor(localHotkeyMonitor) }
        if let globalHotkeyMonitor { NSEvent.removeMonitor(globalHotkeyMonitor) }
        localHotkeyMonitor = nil
        globalHotkeyMonitor = nil
    }

    private func takeHotkey(_ event: NSEvent, global: Bool) -> Bool {
        if event.isARepeat { return false }
        let listening = mode == .live || showAssignControl
        if global {
            guard show.globalHotkeys else { return false }
            if NSApp.isActive && (!listening || Self.isTyping) { return false }
        } else {
            guard listening, NSApp.isActive, !Self.isTyping else { return false }
        }
        guard let chord = HotkeyChord(event: event) else { return false }
        let down = event.type == .keyDown
        do {
            let result = try host.handleHotkey(chord, down: down)
            acceptControl(result, announced: chord.label)
            return result.learned || result.learning || !result.commands.isEmpty
        } catch {
            status = "\(error)"
            return true
        }
    }

    private static var isTyping: Bool {
        guard let responder = NSApp.keyWindow?.firstResponder else { return false }
        return responder is NSTextView || responder is NSTextField
    }

    var playbackOrder: [String] { show.playbacks.map(\.id) }

    var currentPage: Page? {
        let pageID = snapshot?.page ?? show.pages.first?.id
        return show.pages.first { $0.id == pageID } ?? show.pages.first
    }

    var pagePlaybacks: [Playback] {
        guard let page = currentPage else { return show.playbacks }
        let listed = page.playbackIDs.compactMap { id in show.playbacks.first { $0.id == id } }
        return listed.isEmpty ? show.playbacks : listed
    }

    var selectedPlayback: Playback? {
        show.playbacks.first { $0.id == selectedPlaybackID } ?? pagePlaybacks.first
    }

    func outlineColor(_ owner: String?) -> Color {
        guard let owner else { return Color.white.opacity(0.25) }
        return ConsoleTheme.playback(owner, order: playbackOrder)
    }

    func edit(_ body: (inout Show) -> Void) {
        guard !locked else { return }
        var copy = show
        body(&copy)
        // Text fields and steppers write their current value during layout.
        // Publishing that again retriggers layout forever.
        guard copy != show else { return }
        if !applyingHistory {
            history.record(show)
        }
        show = copy
        syncSpatialPreview()
        scheduleRebuild()
        markDirty()
    }

    var spatialEffect: CueEffect? {
        if let id = previewingEffectID {
            if let effect = show.cues.flatMap(\.effects).first(where: { $0.id == id }) { return effect }
            if let effect = show.presets.flatMap(\.effects).first(where: { $0.id == id }) { return effect }
        }
        if let cue = show.cues.first(where: { $0.id == selectedCueID }) {
            return cue.effects.first { $0.kind.usesVenue }
        }
        return nil
    }

    func updateSpatialEffect(_ body: (inout CueEffect) -> Void) {
        guard let current = spatialEffect else { return }
        if let cue = show.cues.first(where: { $0.effects.contains { $0.id == current.id } }) {
            updateCue(cue.id) { cue in
                guard let index = cue.effects.firstIndex(where: { $0.id == current.id }) else { return }
                body(&cue.effects[index])
            }
            return
        }
        edit { show in
            guard let presetIndex = show.presets.firstIndex(where: { $0.effects.contains { $0.id == current.id } }),
                  let index = show.presets[presetIndex].effects.firstIndex(where: { $0.id == current.id }) else { return }
            body(&show.presets[presetIndex].effects[index])
        }
    }

    func toggleSpatialPreview(_ effect: CueEffect) {
        if previewingEffectID == effect.id {
            previewingEffectID = nil
            host.setSpatialPreview(nil)
        } else {
            previewingEffectID = effect.id
            host.setSpatialPreview(effect)
        }
    }

    private func syncSpatialPreview() {
        guard let id = previewingEffectID else { return }
        let effect = show.cues.flatMap(\.effects).first { $0.id == id }
            ?? show.presets.flatMap(\.effects).first { $0.id == id }
        host.setSpatialPreview(effect)
    }

    func moveFixture(_ id: String, x: Double, y: Double) {
        guard !locked, let index = show.fixtures.firstIndex(where: { $0.id == id }) else { return }
        let room = PlotMath.room(show)
        var fixture = show.fixtures[index]
        var pose = VenueMath.millimeters(fixture, room: room)
        pose.xMM = min(1, max(0.02, x)) * room.widthMM
        pose.yMM = min(1, max(0.02, y)) * room.depthMM
        VenueMath.write(pose, to: &fixture, room: room)
        show.fixtures[index] = fixture
        markDirty()
    }

    /// Park fixtures in the storage strip. They stay patched and disappear from the plot.
    func parkFixtures(_ ids: Set<String>) {
        guard !locked, !ids.isEmpty else { return }
        edit { show in
            show = PlotStorage.park(ids, in: show)
        }
    }

    /// Drop a stored or plotted fixture at a plot-space point. Clears storage.
    func dropFixture(_ id: String, x: Double, y: Double) {
        guard !locked else { return }
        edit { show in
            if let next = try? PlotStorage.drop(id, x: x, y: y, in: show) {
                show = next
            }
        }
    }

    /// Apply a fixture-manager edit. A thrown error is shown and the show stays as it was.
    func replaceShow(_ body: (Show) throws -> Show) {
        guard !locked else { return }
        do {
            let next = try body(show)
            edit { $0 = next }
        } catch {
            alertText = "\(error)"
        }
    }

    /// Drag on the stage visualizer. The normalized point is stored on the fixture and saved with the show.
    func dragFixtureOnStage(_ id: String, x: Double, y: Double, snap: Int = 0) {
        guard !locked, let index = show.fixtures.firstIndex(where: { $0.id == id }) else { return }
        var fixture = show.fixtures[index]
        let spot = StageGridSnap.snap(x: x, y: y, divisions: snap)
        StagePlacement.place(&fixture, x: spot.x, y: spot.y, room: PlotMath.room(show), index: index, count: show.fixtures.count)
        show.fixtures[index] = fixture
        markDirty()
    }

    /// Height in millimetres, saved with the show. Parked fixtures stay in the storage strip.
    func setFixtureHeight(_ id: String, millimeters: Double) {
        guard !locked, let index = show.fixtures.firstIndex(where: { $0.id == id }) else { return }
        var fixture = show.fixtures[index]
        guard !fixture.isParked else { return }
        let room = PlotMath.room(show)
        var pose = VenueMath.millimeters(fixture, room: room, index: index, count: show.fixtures.count)
        let clamped = min(room.heightMM, max(0, millimeters))
        guard abs(pose.zMM - clamped) >= 0.5 else { return }
        pose.zMM = clamped
        VenueMath.write(pose, to: &fixture, room: room)
        show.fixtures[index] = fixture
        markDirty()
    }

    /// Hang direction is yaw in degrees. 0 faces downstage. A floor mount points the home beam up.
    func setFixtureHang(_ id: String, yawDegrees: Double, floorMount: Bool) {
        guard !locked, let index = show.fixtures.firstIndex(where: { $0.id == id }) else { return }
        var fixture = show.fixtures[index]
        guard !fixture.isParked else { return }
        let room = PlotMath.room(show)
        var pose = VenueMath.millimeters(fixture, room: room, index: index, count: show.fixtures.count)
        pose.yaw = StageVisualizerMath.wrapYaw(yawDegrees)
        let yawChanged = abs((fixture.rotation ?? 0) - pose.yaw) > 0.05 || (fixture.rotation == nil && pose.yaw != 0)
        guard yawChanged || fixture.floorMount != floorMount else { return }
        VenueMath.write(pose, to: &fixture, room: room)
        fixture.floorMount = floorMount
        show.fixtures[index] = fixture
        markDirty()
    }

    func placeSelection(xMM: Double, yMM: Double) {
        guard !locked else { return }
        edit { show in
            let ids = show.fixtures.map(\.id).filter { selectedFixtureIDs.contains($0) }
            guard let anchorID = ids.first, let anchorIndex = show.fixtures.firstIndex(where: { $0.id == anchorID }) else { return }
            let room = PlotMath.room(show)
            let anchor = VenueMath.millimeters(show.fixtures[anchorIndex], room: room)
            let dx = xMM - anchor.xMM
            let dy = yMM - anchor.yMM
            for id in ids {
                guard let index = show.fixtures.firstIndex(where: { $0.id == id }) else { continue }
                var fixture = show.fixtures[index]
                var pose = VenueMath.millimeters(fixture, room: room)
                pose.xMM += dx
                pose.yMM += dy
                VenueMath.write(pose, to: &fixture, room: room)
                show.fixtures[index] = fixture
            }
        }
    }

    func placeFixturesWithoutAPosition() {
        guard !locked else { return }
        edit { show in
            let room = PlotMath.room(show)
            let columns = max(1, Int(room.widthMM / 1_000))
            var slot = 0
            for index in show.fixtures.indices where show.fixtures[index].xMM == nil && show.fixtures[index].stageX == nil && !show.fixtures[index].isParked {
                var fixture = show.fixtures[index]
                let column = slot % columns
                let row = slot / columns
                var pose = VenueMath.millimeters(fixture, room: room, index: index, count: show.fixtures.count)
                pose.xMM = (Double(column) + 0.5) * 1_000
                pose.yMM = (Double(row) + 0.5) * 1_000
                pose.zMM = fixture.zMM ?? fixture.heightMM ?? room.heightMM * 0.75
                VenueMath.write(pose, to: &fixture, room: room)
                show.fixtures[index] = fixture
                slot += 1
            }
        }
    }

    func storeBeamPositions() {
        guard !locked else { return }
        edit { show in
            let room = PlotMath.room(show)
            for index in show.fixtures.indices where selectedFixtureIDs.isEmpty || selectedFixtureIDs.contains(show.fixtures[index].id) {
                guard let type = show.fixtureTypes.first(where: { $0.id == show.fixtures[index].typeID }),
                      let mode = type.modes.first(where: { $0.id == show.fixtures[index].modeID }),
                      let cells = mode.beams?.cells, cells.count > 1 else { continue }
                VenueMath.storeCells(&show.fixtures[index], cells: cells, room: room, symbolWidthMM: type.physical?.widthMM ?? 400)
            }
        }
    }

    func setSelectionPose(zMM: Double? = nil, yaw: Double? = nil) {
        guard !locked else { return }
        edit { show in
            let room = PlotMath.room(show)
            for index in show.fixtures.indices where selectedFixtureIDs.contains(show.fixtures[index].id) {
                var fixture = show.fixtures[index]
                var pose = VenueMath.millimeters(fixture, room: room)
                if let zMM { pose.zMM = zMM }
                if let yaw { pose.yaw = yaw }
                VenueMath.write(pose, to: &fixture, room: room)
                show.fixtures[index] = fixture
            }
        }
    }

    func toggleFixture(_ id: String, exclusive: Bool) {
        if exclusive || !NSEvent.modifierFlags.contains(.command) {
            selectedFixtureIDs = [id]
        } else if selectedFixtureIDs.contains(id) {
            selectedFixtureIDs.remove(id)
        } else {
            selectedFixtureIDs.insert(id)
        }
    }

    func level(attribute: String) -> Double {
        guard let id = selectedFixtureIDs.sorted().first else { return 0 }
        return host.level(fixture: id, attribute: attribute) ?? 0
    }

    func tapTempo() -> Double {
        var bpm = 120.0
        host.command { bpm = $0.tapTempo() }
        publishNow()
        return bpm
    }

    func setLevel(attribute: String, value: Double) {
        guard !locked else { return }
        
        // Get the current apply mode for this attribute, defaulting to .absolute
        let applyMode = applyModes[attribute] ?? .absolute
        
        // For attributes that support apply modes (dimmer, focus, zoom, iris), we need to handle them specially
        if ["dimmer", "focus", "zoom", "iris"].contains(attribute) {
            // Apply the level using ApplyMath with per-fixture override values
            for fixtureID in selectedFixtureIDs {
                let previousValue = host.overrideValue(fixture: fixtureID, attribute: attribute)
                let currentValue = host.level(fixture: fixtureID, attribute: attribute) ?? 0
                
                let newValue = ApplyMath.apply(mode: applyMode, newValue: value, previousValue: previousValue, currentValue: currentValue)
                host.setProgrammer(fixtures: [fixtureID], attribute: attribute, value: newValue)
            }
        } else {
            // For other attributes, use the standard behavior
            host.setProgrammer(fixtures: selectedFixtureIDs, attribute: attribute, value: value)
        }
        publishNow()
    }

    /// MA-style command line ("1 thru 4 at 50"). Selects the fixtures; "at" sets their dimmer.
    @discardableResult
    func runCommandLine(_ text: String) -> Bool {
        guard !locked, let selection = ConsoleCommand.parse(text) else { return false }
        let ids = ConsoleCommand.fixtureIDs(selection, fixtures: show.fixtures)
        selectedFixtureIDs = Set(ids)
        if let level = selection.level {
            host.setProgrammer(fixtures: Set(ids), attribute: "dimmer", value: level)
        }
        publishNow()
        return true
    }

    /// Arrow-key nudge of pan/tilt for the selection (Shift = fine).
    func nudgePosition(dx: Int, dy: Int, fine: Bool) {
        guard !locked else { return }
        for id in selectedFixtureIDs {
            for (attribute, steps) in [("pan", dx), ("tilt", dy)] where steps != 0 {
                guard let current = host.level(fixture: id, attribute: attribute) else { continue }
                host.setProgrammer(fixtures: [id], attribute: attribute, value: PositionNudge.apply(current, steps: steps, fine: fine))
            }
        }
        publishNow()
    }

    func displayedLevel(fixture: String, attribute: String) -> Double {
        host.level(fixture: fixture, attribute: attribute) ?? 0
    }

    func clearProgrammer() {
        host.clearProgrammer()
        publishNow()
    }

    func storeIntoSelectedCue() {
        guard !locked else { return }
        guard let cueID = selectedCueID ?? selectedPlayback?.cueIDs.first else {
            alertText = "Select a cue to store into."
            return
        }
        do {
            let updated = try host.store(selection: selectedFixtureIDs, cueID: cueID, into: show)
            show = updated
            lastGood = updated
            markDirty()
            publishNow()
            status = "Stored into \(cueID)"
        } catch {
            alertText = "\(error)"
        }
    }

    func importFile(extensions: [String]) {
        guard !locked else { return }
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        if extensions.contains("gdtf") {
            panel.allowedContentTypes = [.data]
        } else if extensions.contains("lightkeyproj") {
            var types: [UTType] = [.data, .xml]
            if let project = UTType(filenameExtension: "lightkeyproj") { types.insert(project, at: 0) }
            panel.allowedContentTypes = types
            panel.allowsOtherFileTypes = true
        } else if extensions.contains("json") {
            panel.allowedContentTypes = [.json]
        } else if extensions.contains("csv") {
            panel.allowedContentTypes = [.commaSeparatedText, .tabSeparatedText, .plainText]
        } else {
            panel.allowedContentTypes = [.xml, .data]
        }
        guard panel.runModal() == .OK, let url = panel.url, let data = try? Data(contentsOf: url) else { return }
        importExternal(data: data, filename: url.lastPathComponent)
    }

    func reportUnavailable(_ kind: ImportKind) {
        alertText = ShowImport.hooks.first { $0.kind == kind }?.summary ?? "\(kind.rawValue) is not implemented."
    }

    func importExternal(data: Data, filename: String) {
        guard !locked else { return }
        do {
            switch try ShowImport.importData(data, filename: filename, library: show.fixtureTypes) {
            case .fixture(let type, let report):
                var copy = show
                let stored = ProfileCopy.importType(type, into: &copy.fixtureTypes)
                let added = copy.fixtureTypes.count != show.fixtureTypes.count
                try host.install(copy)
                show = copy
                lastGood = copy
                markDirty()
                status = added ? "Imported \(stored.name)" : "\(stored.name) is already in the show"
                alertText = report.summary.isEmpty ? nil : report.summary
                publishNow()
            case .show(let imported, let report):
                try host.install(imported)
                show = imported
                lastGood = imported
                fileURL = nil
                fileLabel = filename
                selectedFixtureIDs = []
                selectedPlaybackID = nil
                selectedCueID = nil
                selectDefaults()
                markDirty()
                status = "Imported \(filename)"
                writeImportLog(report)
                alertText = report.summary.isEmpty ? nil : report.summary
                publishNow()
            }
        } catch {
            alertText = "\(error)"
        }
    }

    func saveProfile(_ type: FixtureType) {
        settledProfileCopies.remove(type.id)
        guard !ProfileCopy.isReadOnly(type) else {
            alertText = ProfileCopy.editPrompt
            return
        }
        if let index = userProfiles.firstIndex(where: { $0.id == type.id }) {
            userProfiles[index] = type
        } else {
            userProfiles.append(type)
        }
        writeLibrary(type)
        guard show.fixtureTypes.contains(where: { $0.id == type.id }) else { return }
        edit { show in
            try? ProfileCopy.update(type, in: &show.fixtureTypes)
        }
    }

    @discardableResult
    func makeCustomCopy(of source: FixtureType) -> FixtureType {
        var copy = show
        let taken = Set(copy.fixtureTypes.map(\.id)).union(userProfiles.map(\.id))
        let created = ProfileCopy.duplicate(source, name: "", taken: taken)
        copy.fixtureTypes.append(created)
        if let index = userProfiles.firstIndex(where: { $0.id == created.id }) {
            userProfiles[index] = created
        } else {
            userProfiles.append(created)
        }
        writeLibrary(created)
        replace(copy)
        status = "Custom copy of \(source.name)"
        return created
    }

    func considerProfileUpdate(of copy: FixtureType) {
        guard profileLeaveQuestion == nil, profileFlagPrompt == nil else { return }
        guard copy.origin == .custom, let sourceID = copy.sourceID else { return }
        guard !settledProfileCopies.contains(copy.id) else { return }
        let count = show.fixtures.filter { $0.typeID == sourceID }.count
        guard count > 0 else { return }
        let sourceName = copy.sourceName ?? show.fixtureTypes.first { $0.id == sourceID }?.name ?? sourceID
        profileLeaveTitle = ProfileCopy.updateQuestion(count: count, original: sourceName, edited: copy.name)
        profileLeaveQuestion = ProfileLeaveQuestion(
            sourceID: sourceID,
            sourceName: sourceName,
            copyID: copy.id,
            copyName: copy.name,
            count: count
        )
    }

    func settleProfileLeave() {
        let yes = profileLeaveChoice ?? false
        profileLeaveChoice = nil
        guard let question = profileLeaveQuestion else { return }
        profileLeaveQuestion = nil
        guard yes, let copy = show.fixtureTypes.first(where: { $0.id == question.copyID }) else {
            settledProfileCopies.insert(question.copyID)
            return
        }
        let plan = ProfileCopy.plan(fixtures: show.fixtures, types: show.fixtureTypes, copy: copy)
        if plan.flags.isEmpty {
            if commitProfileUpdate(plan) { settledProfileCopies.insert(question.copyID) }
        } else {
            pendingProfileUpdate = plan
            profileFlagPrompt = ProfileCopy.flagSummary(plan.flags)
        }
    }

    func settleProfileFlags() {
        let yes = profileFlagChoice ?? false
        profileFlagChoice = nil
        let plan = pendingProfileUpdate
        pendingProfileUpdate = nil
        profileFlagPrompt = nil
        guard let plan else { return }
        if yes {
            if commitProfileUpdate(plan) { settledProfileCopies.insert(plan.copyID) }
        } else {
            settledProfileCopies.insert(plan.copyID)
        }
    }

    func undoProfileUpdate() {
        guard let plan = profileUpdateUndo else { return }
        var copy = show
        ProfileCopy.undo(plan, on: &copy.fixtures)
        guard replace(copy) else { return }
        profileUpdateUndo = nil
        settledProfileCopies.remove(plan.copyID)
        status = "Restored fixtures to \(plan.sourceName)"
    }

    @discardableResult
    private func commitProfileUpdate(_ plan: ProfileUpdatePlan) -> Bool {
        var copy = show
        ProfileCopy.apply(plan, to: &copy.fixtures)
        guard replace(copy) else { return false }
        profileUpdateUndo = plan
        status = "Updated \(plan.assignments.count) fixtures to \(plan.copyName)"
        return true
    }

    func addProfileToShow(_ type: FixtureType) {
        guard !locked else { return }
        guard !show.fixtureTypes.contains(where: { $0.id == type.id }) else {
            status = "\(type.name) is already in the show"
            return
        }
        var copy = show
        copy.fixtureTypes.append(type)
        replace(copy)
        status = "Added \(type.name)"
    }

    func exportProfile(_ type: FixtureType, gdtf: Bool) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = gdtf ? "\(type.id).gdtf" : "\(type.id).json"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = gdtf ? GDTFExport.zip(type) : (try GDTFExport.json(type))
            try data.write(to: url, options: .atomic)
            status = "Exported \(url.lastPathComponent)"
        } catch {
            alertText = "\(error)"
        }
    }

    func storeGoboImage(_ url: URL) -> String {
        let folder = ShowFile.supportDirectory().appendingPathComponent("Gobos", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let destination = folder.appendingPathComponent(url.lastPathComponent)
        try? FileManager.default.removeItem(at: destination)
        try? FileManager.default.copyItem(at: url, to: destination)
        return "file:\(destination.lastPathComponent)"
    }

    private func writeLibrary(_ type: FixtureType) {
        let url = ShowFile.supportDirectory().appendingPathComponent("Profiles", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        if let data = try? GDTFExport.json(type) {
            try? data.write(to: url.appendingPathComponent("\(type.id).json"), options: .atomic)
        }
    }

    private static func loadProfiles() -> [FixtureType] {
        let folder = ShowFile.supportDirectory().appendingPathComponent("Profiles", isDirectory: true)
        let urls = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return urls.compactMap { url in
            guard url.pathExtension == "json", let data = try? Data(contentsOf: url) else { return nil }
            if let type = try? JSONDecoder().decode(FixtureType.self, from: data), !ProfileCopy.isReadOnly(type) {
                return type
            }
            return nil
        }.sorted { $0.name < $1.name }
    }

    func importPersonalities(data: Data, table: Bool) {
        guard !locked else { return }
        do {
            let type = try table ? FixtureImport.lightkeyTable(data) : FixtureImport.openFixtureLibrary(data)
            var copy = show
            let stored = ProfileCopy.importType(type, into: &copy.fixtureTypes)
            let added = copy.fixtureTypes.count != show.fixtureTypes.count
            try host.install(copy)
            show = copy
            lastGood = copy
            markDirty()
            status = added ? "Imported \(stored.name)" : "\(stored.name) is already in the show"
            publishNow()
        } catch {
            alertText = "\(error)"
        }
    }

    func addFixtures(typeID: String, modeID: String, name: String, count: Int, universe: Int, address: Int) {
        guard !locked else { return }
        do {
            guard let type = show.fixtureTypes.first(where: { $0.id == typeID }),
                  let mode = type.modes.first(where: { $0.id == modeID }) else {
                throw LightError("Choose a fixture type and mode")
            }
            let placed = FixtureMath.place(
                count: max(1, count),
                footprint: FixtureMath.footprint(mode),
                universe: universe,
                address: address,
                show: show
            )
            guard placed.count == max(1, count) else { throw LightError("Not enough free DMX addresses") }
            var copy = show
            var taken = Set(copy.fixtures.map(\.id))
            var ids: [String] = []
            let total = max(1, count)
            let base = name.isEmpty ? type.name : name
            let numbered = BatchRename.names(pattern: base, start: 1, count: total, pad: 0)
            for (offset, spot) in placed.enumerated() {
                let label = total == 1 ? base.replacingOccurrences(of: "#", with: "1") : numbered[offset]
                let id = FixtureMath.uniqueID(label, taken: taken)
                taken.insert(id)
                ids.append(id)
                copy.fixtures.append(Fixture(
                    id: id,
                    name: label,
                    typeID: typeID,
                    modeID: modeID,
                    universe: spot.universe,
                    address: spot.address
                ))
            }
            try host.install(copy)
            show = copy
            lastGood = copy
            selectedFixtureIDs = Set(ids)
            markDirty()
            status = "Patched \(ids.count) fixture\(ids.count == 1 ? "" : "s")"
            publishNow()
        } catch {
            alertText = "\(error)"
        }
    }

    func deleteSelectedFixtures() {
        guard !locked, !selectedFixtureIDs.isEmpty else { return }
        let ids = selectedFixtureIDs
        var copy = show
        copy.fixtures.removeAll { ids.contains($0.id) }
        for index in copy.groups.indices {
            copy.groups[index].fixtureIDs.removeAll { ids.contains($0) }
        }
        for index in copy.presets.indices {
            for id in ids { copy.presets[index].fixtureValues.removeValue(forKey: id) }
        }
        for index in copy.cues.indices {
            for id in ids { copy.cues[index].fixtureValues.removeValue(forKey: id) }
            copy.cues[index].blackoutWhileMoving.removeAll { ids.contains($0) }
        }
        selectedFixtureIDs.removeAll()
        replace(copy)
    }

    func addGroup() {
        guard !locked else { return }
        var copy = show
        let id = FixtureMath.uniqueID("group", taken: Set(copy.groups.map(\.id)))
        let ordered = copy.fixtures.map(\.id).filter { selectedFixtureIDs.contains($0) }
        copy.groups.append(Group(id: id, name: "Group \(copy.groups.count + 1)", fixtureIDs: ordered))
        replace(copy)
    }

    func moveGroupMember(_ groupID: String, _ fixtureID: String, by delta: Int) {
        guard !locked else { return }
        edit { show in
            guard let index = show.groups.firstIndex(where: { $0.id == groupID }),
                  let from = show.groups[index].fixtureIDs.firstIndex(of: fixtureID) else { return }
            let to = from + delta
            guard show.groups[index].fixtureIDs.indices.contains(to) else { return }
            show.groups[index].fixtureIDs.swapAt(from, to)
        }
    }

    func selectGroup(_ id: String) {
        var members: [String] = []
        host.command { members = $0.fixtures(inGroup: id) }
        selectedFixtureIDs = Set(members)
    }

    func adjustGroup(_ id: String, attribute: String, change: GroupChange) {
        guard !locked else { return }
        perform { try $0.adjustGroup(id, attribute: attribute, change: change) }
    }

    func deleteGroup(_ id: String) {
        guard !locked else { return }
        var copy = show
        copy.groups.removeAll { $0.id == id }
        for index in copy.groups.indices {
            copy.groups[index].childGroupIDs.removeAll { $0 == id }
        }
        for index in copy.cues.indices {
            copy.cues[index].groupValues.removeValue(forKey: id)
            if copy.cues[index].fullRigGroup == id { copy.cues[index].fullRigGroup = nil }
        }
        for index in copy.presets.indices {
            copy.presets[index].groupValues.removeValue(forKey: id)
        }
        replace(copy)
    }

    func storePreset() {
        guard !locked else { return }
        var values: [String: [String: CueCell]] = [:]
        let ids = selectedFixtureIDs.isEmpty ? Set(show.fixtures.map(\.id)) : selectedFixtureIDs
        for fixture in show.fixtures where ids.contains(fixture.id) {
            for channel in FixtureMath.channels(of: fixture, in: show) where !channel.gap {
                let value = host.level(fixture: fixture.id, attribute: channel.attribute) ?? channel.defaultValue
                values[fixture.id, default: [:]][channel.attribute] = CueCell(value: value)
            }
        }
        var copy = show
        let id = FixtureMath.uniqueID("preset", taken: Set(copy.presets.map(\.id)))
        copy.presets.append(Preset(id: id, name: "Preset \(copy.presets.count + 1)", fixtureValues: values))
        replace(copy)
        status = "Stored preset"
    }

    @discardableResult func importCuesJSON(_ text: String) -> Bool {
        let cues = ShowCueImport.decode(text)
        if cues.isEmpty {
            status = "No cues found in that JSON"
            return false
        }
        
        let unknown = ShowCueImport.unknownFixtures(cues, in: show)
        let copy = ShowCueImport.merged(show, cues: cues, playbackName: ShowCueImport.songName(cues))
        
        if !replace(copy) {
            return false
        }
        
        status = "Imported \(cues.count) cue(s)" + (unknown.isEmpty ? "" : " (unknown fixtures: " + unknown.joined(separator: ", ") + ")")
        return true
    }
    
    func importCuesFromClipboard() {
        let text = NSPasteboard.general.string(forType: .string) ?? ""
        importCuesJSON(text)
    }

    func applyPreset(_ id: String) {
        guard !locked else { return }
        host.activatePalette(id)
        publishNow()
        status = host.paletteIsActive(id) ? "Palette on" : "Palette off"
    }

    @Published var runningSequenceIDs: Set<String> = []

    func toggleSequence(_ id: String) {
        if runningSequenceIDs.contains(id) {
            host.stopSequence(id)
            runningSequenceIDs.remove(id)
        } else {
            host.startSequence(id)
            runningSequenceIDs.insert(id)
        }
        publishNow()
    }

    func setSequenceRepeat(_ id: String, _ count: Int?) {
        edit { show in
            guard let index = show.sequences.firstIndex(where: { $0.id == id }) else { return }
            show.sequences[index].repeatCount = count
        }
    }

    func setSequenceStep(_ id: String, step: Int, hold: Double, fade: Double) {
        edit { show in
            guard let index = show.sequences.firstIndex(where: { $0.id == id }) else { return }
            if step >= 0 && step < show.sequences[index].steps.count {
                show.sequences[index].steps[step].hold = max(0, hold)
                show.sequences[index].steps[step].fade = max(0, fade)
            }
        }
    }

    func paletteIsActive(_ id: String) -> Bool {
        host.paletteIsActive(id)
    }

    func overrideLevel(_ attribute: String) -> Double? {
        guard let id = selectedFixtureIDs.sorted().first else { return nil }
        return host.overrideValue(fixture: id, attribute: attribute)
    }

    func fan(_ attribute: String) {
        let ids = show.fixtures.map(\.id).filter { selectedFixtureIDs.contains($0) }
        guard ids.count >= 2 else { return }
        for (index, id) in ids.enumerated() {
            let spread = Double(index) / Double(ids.count - 1)
            host.setProgrammer(fixtures: [id], attribute: attribute, value: spread)
        }
        publishNow()
    }
    
    func fan(_ attribute: String, start: Double, end: Double, shape: FanShape, order: FanOrder = .leftToRight) {
        let selected = show.fixtures.filter { selectedFixtureIDs.contains($0.id) }
        guard selected.count >= 3 else { return }   // Lightkey: fanning needs 3 or more fixtures
        let ids = FanMath.order(selected, by: order)
        let values = FanMath.values(count: ids.count, start: start, end: end, shape: shape)
        for (id, value) in zip(ids, values) { host.setProgrammer(fixtures: [id], attribute: attribute, value: value) }
        publishNow()
    }

    func rememberColor(_ hex: String) {
        edit { show in
            if !show.settings.colorFavorites.contains(hex) {
                show.settings.colorFavorites.append(hex)
            }
            if show.settings.colorFavorites.count > 16 {
                show.settings.colorFavorites.removeFirst(show.settings.colorFavorites.count - 16)
            }
        }
    }

    func applyPresetValues(_ id: String) {
        guard !locked, let preset = show.presets.first(where: { $0.id == id }) else { return }
        var resolved: [String: [String: CueCell]] = [:]
        let lookup = Dictionary(uniqueKeysWithValues: show.groups.map { ($0.id, $0) })
        for (groupID, attributes) in preset.groupValues {
            guard let group = lookup[groupID] else { continue }
            let members = GroupMath.orderedMembers(group, groups: lookup)
            for member in members {
                for (attribute, cell) in attributes { resolved[member, default: [:]][attribute] = cell }
            }
        }
        for (fixtureID, attributes) in preset.fixtureValues {
            for (attribute, cell) in attributes { resolved[fixtureID, default: [:]][attribute] = cell }
        }
        let limit = selectedFixtureIDs
        for (fixtureID, attributes) in resolved where limit.isEmpty || limit.contains(fixtureID) {
            for (attribute, cell) in attributes where !cell.release {
                host.setProgrammer(fixtures: [fixtureID], attribute: attribute, value: cell.value)
            }
        }
        publishNow()
    }

    func deletePreset(_ id: String) {
        guard !locked else { return }
        var copy = show
        copy.presets.removeAll { $0.id == id }
        for index in copy.cues.indices {
            copy.cues[index].presets.removeAll { $0 == id }
        }
        replace(copy)
    }

    func addCueList() {
        guard !locked else { return }
        var copy = show
        let cueID = FixtureMath.uniqueID("cue", taken: Set(copy.cues.map(\.id)))
        copy.cues.append(Cue(id: cueID, name: "Cue 1"))
        let playbackID = FixtureMath.uniqueID("list", taken: Set(copy.playbacks.map(\.id)))
        let priority = min(999_999, (copy.playbacks.map(\.priority).max() ?? 0) + 10)
        copy.playbacks.append(Playback(
            id: playbackID,
            name: "Cue list \(copy.playbacks.count + 1)",
            priority: priority,
            cueIDs: [cueID],
            button: .go
        ))
        if copy.pages.isEmpty {
            copy.pages = [Page(id: 1, name: "Main", playbackIDs: [playbackID])]
        } else {
            let pageID = snapshot?.page ?? copy.pages[0].id
            if let index = copy.pages.firstIndex(where: { $0.id == pageID }) {
                copy.pages[index].playbackIDs.append(playbackID)
            }
        }
        selectedPlaybackID = playbackID
        selectedCueID = cueID
        replace(copy)
    }

    func addCue() {
        guard !locked, let playbackID = selectedPlayback?.id,
              let index = show.playbacks.firstIndex(where: { $0.id == playbackID }) else { return }
        var copy = show
        let cueID = FixtureMath.uniqueID("cue", taken: Set(copy.cues.map(\.id)))
        let number = copy.playbacks[index].cueIDs.count + 1
        copy.cues.append(Cue(id: cueID, name: "Cue \(number)"))
        copy.playbacks[index].cueIDs.append(cueID)
        selectedCueID = cueID
        replace(copy)
    }

    /// One step: a new cue on the current list, named, then the programmer is cleared so Go can play it.
    func recordProgrammer(named name: String, fade: Double) {
        guard !locked else { return }
        var snapshot: [String: [String: Double]] = [:]
        perform { snapshot = $0.programmerSnapshot() }
        do {
            let recorded = try OperatorCue.record(
                show: show,
                programmer: snapshot,
                name: name,
                fade: fade,
                playbackID: selectedPlaybackID
            )
            guard installRecorded(recorded.show) else { return }
            selectedPlaybackID = recorded.playbackID
            selectedCueID = recorded.cueID
            clearProgrammer()
            status = "Recorded \(recorded.name). Programmer cleared."
        } catch {
            alertText = "\(error)"
        }
    }

    /// Update overwrites attributes the programmer is touching. Merge keeps values the cue already stores.
    func applyProgrammer(_ mode: StoreMode) {
        guard !locked else { return }
        guard let cueID = selectedCueID else {
            status = "Select a cue to update, or record a new one."
            return
        }
        var snapshot: [String: [String: Double]] = [:]
        perform { snapshot = $0.programmerSnapshot() }
        do {
            let updated = try OperatorCue.apply(show: show, cueID: cueID, programmer: snapshot, mode: mode)
            guard installRecorded(updated) else { return }
            let label = mode == .merge ? "Merged into" : "Updated"
            let cueName = show.cues.first { $0.id == cueID }?.name ?? cueID
            status = "\(label) \(cueName)"
        } catch {
            alertText = "\(error)"
        }
    }

    private func installRecorded(_ copy: Show) -> Bool {
        guard copy != show else { return false }
        if !applyingHistory { history.record(show) }
        return replace(copy)
    }

    func deleteSelectedCue() {
        guard !locked, let cueID = selectedCueID else { return }
        var copy = show
        for index in copy.playbacks.indices {
            copy.playbacks[index].cueIDs.removeAll { $0 == cueID }
        }
        if copy.playbacks.contains(where: { $0.cueIDs.isEmpty }) {
            alertText = "A cue list has to keep at least one cue. Delete the list instead."
            return
        }
        copy.cues.removeAll { $0.id == cueID }
        selectedCueID = copy.playbacks.first { $0.id == selectedPlaybackID }?.cueIDs.first
        replace(copy)
    }

    func deleteSelectedPlayback() {
        guard !locked, let playbackID = selectedPlaybackID else { return }
        var copy = show
        let removedCues = copy.playbacks.first { $0.id == playbackID }?.cueIDs ?? []
        copy.playbacks.removeAll { $0.id == playbackID }
        let stillUsed = Set(copy.playbacks.flatMap(\.cueIDs))
        copy.cues.removeAll { removedCues.contains($0.id) && !stillUsed.contains($0.id) }
        for index in copy.pages.indices {
            copy.pages[index].playbackIDs.removeAll { $0 == playbackID }
        }
        copy.midi.removeAll { $0.playbackID == playbackID }
        selectedPlaybackID = copy.playbacks.first?.id
        selectedCueID = selectedPlaybackID.flatMap { id in copy.playbacks.first { $0.id == id }?.cueIDs.first }
        host.setMIDI(copy.midi)
        replace(copy)
    }

    func updateCue(_ id: String, _ body: (inout Cue) -> Void) {
        guard let index = show.cues.firstIndex(where: { $0.id == id }) else { return }
        edit { show in body(&show.cues[index]) }
    }

    func updatePlayback(_ id: String, _ body: (inout Playback) -> Void) {
        guard let index = show.playbacks.firstIndex(where: { $0.id == id }) else { return }
        edit { show in body(&show.playbacks[index]) }
    }

    /// Renumber all cues in a playback's cue list
    func renumberCues(in playbackID: String) {
        guard let playback = show.playbacks.first(where: { $0.id == playbackID }),
              !playback.cueIDs.isEmpty else { return }
        
        // Get the names of all cues in cue order
        let cueNames = playback.cueIDs.compactMap { cueID in
            show.cues.first { $0.id == cueID }?.name ?? cueID
        }
        
        // Renumber them using the engine helper
        let renumberedNames = CueNumbering.renumber(cueNames)
        
        // Update the cues with new names
        edit { show in
            for (index, cueID) in playback.cueIDs.enumerated() {
                if let cueIndex = show.cues.firstIndex(where: { $0.id == cueID }) {
                    show.cues[cueIndex].name = renumberedNames[index]
                }
            }
        }
    }

    /// Remove number prefixes from all cues in a playback's cue list
    func removeCueNumbers(in playbackID: String) {
        guard let playback = show.playbacks.first(where: { $0.id == playbackID }),
              !playback.cueIDs.isEmpty else { return }
        
        // Get the names of all cues in cue order
        let cueNames = playback.cueIDs.compactMap { cueID in
            show.cues.first { $0.id == cueID }?.name ?? cueID
        }
        
        // Remove numbers using the engine helper
        let newNames = CueNumbering.removeNumbers(cueNames)
        
        // Update the cues with new names
        edit { show in
            for (index, cueID) in playback.cueIDs.enumerated() {
                if let cueIndex = show.cues.firstIndex(where: { $0.id == cueID }) {
                    show.cues[cueIndex].name = newNames[index]
                }
            }
        }
    }

    func updateFixture(_ id: String, _ body: (inout Fixture) -> Void) {
        guard let index = show.fixtures.firstIndex(where: { $0.id == id }) else { return }
        edit { show in body(&show.fixtures[index]) }
    }

    func toggleBlackoutWhileMoving(fixture: String, cue: String) {
        updateCue(cue) { cue in
            if let index = cue.blackoutWhileMoving.firstIndex(of: fixture) {
                cue.blackoutWhileMoving.remove(at: index)
            } else {
                cue.blackoutWhileMoving.append(fixture)
            }
        }
    }

    func go(_ id: String? = nil) {
        guard let id = id ?? selectedPlayback?.id else { return }
        perform { try $0.go(id) }
    }

    func back(_ id: String? = nil) {
        guard let id = id ?? selectedPlayback?.id else { return }
        perform { try $0.back(id) }
    }

    func goto(_ id: String, cue: Int) {
        perform { try $0.goto(id, cue: cue) }
    }

    func release(_ id: String) {
        perform { try $0.release(id) }
    }

    func press(_ id: String, down: Bool) {
        perform { try $0.press(id, down: down) }
    }

    func stepFrame(_ title: String, forward: Bool) {
        perform { try $0.stepFrame(title, forward: forward) }
    }

    func deactivateFrame(_ title: String) {
        perform { try $0.deactivateFrame(title) }
    }

    func setFader(_ id: String, _ value: Double) {
        let clamped = min(1, max(0, value))
        host.setFader(id, clamped)
        if let index = show.playbacks.firstIndex(where: { $0.id == id }) {
            show.playbacks[index].fader = clamped
        }
        markDirty()
        publishNow()
    }

    /// Effect pad output. Called every animation frame while "Send to lights" is on.
    func setPadOutput(levels: [Double], colors: [PadRGB], cols: Int, rows: Int, enabled: Bool) {
        host.command { $0.setPadOutput(levels: levels, colors: colors, cols: cols, rows: rows, enabled: enabled) }
    }

    /// Samples the finger-paint canvas onto fixture stage positions and merges that layer.
    func setEffectPad(_ pad: EffectPad, enabled: Bool) {
        host.command { $0.setEffectPad(pad, enabled: enabled) }
    }

    /// Saved color favorites, then any preset currently recalled on the palette layer.
    func effectPalette() -> [PadRGB] {
        ShowPalette.colors(
            favorites: show.settings.colorFavorites,
            presets: show.presets,
            activePresetIDs: host.activePaletteIDs()
        )
    }

    func setGrandMaster(_ value: Double) {
        host.command { $0.setGrandMaster(value) }
        publishNow()
    }

    func toggleBlackout() {
        let on = !(snapshot?.blackout ?? false)
        host.command { $0.setBlackout(on) }
        publishNow()
    }

    func setPage(_ id: Int) {
        perform { try $0.setPage(id) }
    }

    func goCue(named name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        perform { try $0.goCue(named: trimmed) }
    }

    func bindings(for request: HotkeyLearn) -> [HotkeyBinding] {
        activeHotkeys.filter { $0.sameTarget(as: request) }
    }

    func beginAssign(_ request: HotkeyLearn) {
        guard canEditHotkeys else {
            status = "Controls are locked."
            return
        }
        if show.hotkeys.isEmpty {
            show.hotkeys = activeHotkeys
            host.setHotkeys(show.hotkeys, locked: show.hotkeysLocked)
        }
        assignRequest = request
        showAssignControl = true
        host.learnHotkey(request)
        hotkeyLearnText = "Press a key, MIDI note or CC, OSC address, or Stream Deck button"
    }

    func cancelAssign() {
        host.cancelHotkeyLearn()
        hotkeyLearnText = nil
        showAssignControl = false
        assignRequest = nil
    }

    func clearAssignedControls() {
        guard canEditHotkeys, let request = assignRequest else { return }
        show.hotkeys = host.clearControls(request)
        assignRequest = nil
        showAssignControl = false
        hotkeyLearnText = nil
        markDirty()
        status = "Cleared controls"
    }

    func acceptControl(_ result: Engine.HotkeyEventResult, announced: String? = nil) {
        if result.learned {
            show.hotkeys = result.bindings
            hotkeyLearnText = nil
            showAssignControl = false
            assignRequest = nil
            markDirty()
            status = "Saved \(announced ?? "control")"
        }
        for command in result.commands {
            if case .selectGroup(let id) = command { selectGroup(id) }
        }
    }

    func learnHotkey(_ request: HotkeyLearn) {
        guard canEditHotkeys else {
            status = "Hotkeys are locked."
            return
        }
        if show.hotkeys.isEmpty {
            show.hotkeys = activeHotkeys
            host.setHotkeys(show.hotkeys, locked: show.hotkeysLocked)
        }
        host.learnHotkey(request)
        hotkeyLearnText = "Press a key for \(request.action.rawValue)"
        showHotkeyMap = true
    }

    func cancelHotkeyLearn() {
        host.cancelHotkeyLearn()
        hotkeyLearnText = nil
    }

    func setHotkeysLocked(_ on: Bool) {
        guard !locked else { return }
        show.hotkeysLocked = on
        host.setHotkeys(activeHotkeys, locked: on)
        if on { hotkeyLearnText = nil }
        markDirty()
    }

    func setGlobalHotkeys(_ on: Bool) {
        guard canEditHotkeys else { return }
        show.globalHotkeys = on
        if on && !HotkeyAccess.trusted { HotkeyAccess.prompt() }
        restartHotkeyMonitor()
        markDirty()
        status = on
            ? (HotkeyAccess.trusted ? "Background hotkeys on." : "macOS needs Accessibility permission for background hotkeys.")
            : "Background hotkeys off."
    }

    func saveHotkeysAsDefault() {
        guard canEditHotkeys else { return }
        do {
            try HotkeyStore.save(activeHotkeys)
            globalHotkeyDefaults = activeHotkeys
            host.setHotkeyFallback(globalHotkeyDefaults)
            status = "Saved the global hotkey set."
        } catch {
            status = "Could not save the global hotkey set."
        }
    }

    func useGlobalHotkeys() {
        guard canEditHotkeys else { return }
        show.hotkeys = globalHotkeyDefaults
        host.setHotkeys(show.hotkeys, locked: show.hotkeysLocked)
        markDirty()
        status = "Loaded the global hotkey set into this show."
    }

    func deleteHotkey(_ id: String) {
        guard canEditHotkeys else { return }
        var list = activeHotkeys
        list.removeAll { $0.id == id }
        show.hotkeys = list
        host.setHotkeys(list, locked: show.hotkeysLocked)
        markDirty()
    }

    func learn(action: MIDIAction, playback: String? = nil, cue: String? = nil, velocityIsFader: Bool = false, livePage: Int? = nil) {
        guard !locked else { return }
        host.learn(MIDILearn(action: action, playbackID: playback, cueName: cue, velocityIsFader: velocityIsFader, livePage: livePage))
        publishNow()
    }

    func cancelLearn() {
        host.cancelLearn()
        publishNow()
    }

    func deleteMIDI(at offsets: IndexSet) {
        guard !locked else { return }
        var bindings = show.midi
        for index in offsets.sorted(by: >) where bindings.indices.contains(index) {
            bindings.remove(at: index)
        }
        show.midi = bindings
        host.setMIDI(bindings)
        markDirty()
        publishNow()
    }

    func applySettings(_ settings: ShowSettings) {
        guard !locked else { return }
        var copy = show
        copy.settings = settings
        let previousPort = oscPort
        replace(copy)
        midi.selectedSource = copy.settings.midiInputSource
        if copy.settings.oscPort != previousPort {
            oscPort = copy.settings.oscPort
            osc.start(port: oscPort)
        }
    }

    func lock() {
        locked = true
        UserDefaults.standard.set(true, forKey: Self.lockKey)
        host.clearProgrammer()
        publishNow()
        status = "Locked. Volunteers can run the show."
    }

    func unlock(code: String) {
        guard code == show.settings.adminCode else {
            alertText = "That admin code does not match this show."
            return
        }
        locked = false
        showUnlock = false
        UserDefaults.standard.set(false, forKey: Self.lockKey)
        status = "Programming unlocked."
    }

    /// Puts the stock personalities on a show that has none, so Patch can add a fixture without an import.
    func ensureStockLibrary() {
        guard !locked else { return }
        let seeded = FixtureTemplates.installingStock(into: show)
        guard seeded != show else { return }
        if !applyingHistory { history.record(show) }
        _ = replace(seeded)
        status = "Built-in fixtures are ready to patch"
    }

    func newShow() {
        let fresh = FixtureTemplates.installingStock(into: Show(
            name: "Untitled Show",
            fixtureTypes: [],
            fixtures: [],
            cues: [],
            playbacks: [],
            pages: [Page(id: 1, name: "Main", playbackIDs: [])]
        ))
        do {
            try host.install(fresh)
            show = fresh
            lastGood = fresh
            fileURL = nil
            fileLabel = "Unsaved"
            selectedFixtureIDs = []
            selectedPlaybackID = nil
            selectedCueID = nil
            markDirty()
            publishNow()
        } catch {
            alertText = "\(error)"
        }
    }

    func openShow() {
        let panel = NSOpenPanel()
        var types: [UTType] = [.json]
        if let project = UTType(filenameExtension: "lightkeyproj") { types.append(project) }
        panel.allowedContentTypes = types
        panel.allowsOtherFileTypes = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.message = "Open a show, or a Lightkey project (.lightkeyproj) to import it."
        guard panel.runModal() == .OK, let url = panel.url else { return }
        open(url: url)
    }

    func open(url: URL) {
        if url.pathExtension.lowercased() == "lightkeyproj" {
            // A Lightkey project imports into a new, unsaved show; the original file is only read.
            do {
                importExternal(data: try Data(contentsOf: url), filename: url.lastPathComponent)
            } catch {
                alertText = "\(error)"
            }
            return
        }
        do {
            let loaded = try Show.load(from: url)
            try host.install(loaded)
            show = loaded
            lastGood = loaded
            fileURL = url
            fileLabel = url.lastPathComponent
            UserDefaults.standard.set(url.path, forKey: Self.lastPathKey)
            selectDefaults()
            oscPort = loaded.settings.oscPort
            osc.start(port: oscPort)
            status = "Opened \(url.lastPathComponent)"
            publishNow()
        } catch {
            alertText = "\(error)"
        }
    }

    func undo() {
        guard !locked, let previous = history.undo(current: show) else { return }
        applyingHistory = true
        show = previous
        scheduleRebuild()
        markDirty()
        applyingHistory = false
        status = "Undo"
    }

    func redo() {
        guard !locked, let next = history.redo(current: show) else { return }
        applyingHistory = true
        show = next
        scheduleRebuild()
        markDirty()
        applyingHistory = false
        status = "Redo"
    }

    func copyProgrammer() {
        programmerClipboard = host.programmerSnapshot()
        status = "Copied programmer"
    }

    func pasteProgrammer() {
        let targets = selectedFixtureIDs.isEmpty ? Array(programmerClipboard.keys) : Array(selectedFixtureIDs)
        host.pasteProgrammer(programmerClipboard, onto: targets)
        publishNow()
    }

    func storeSelectedCue(_ mode: StoreMode) {
        guard let cueID = selectedCueID, let cue = show.cues.first(where: { $0.id == cueID }) else { return }
        let written = ConsoleParity.write(cue, mode: mode, programmer: host.programmerSnapshot())
        updateCue(cueID) { cue in
            cue.fixtureValues = written.fixtureValues
        }
        status = mode.rawValue.capitalized
    }

    func save() {
        if let fileURL {
            write(to: fileURL)
        } else {
            saveAs()
        }
    }

    func saveAs() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "\(slugFile(show.name)).json"
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        fileURL = url
        fileLabel = url.lastPathComponent
        UserDefaults.standard.set(url.path, forKey: Self.lastPathKey)
        write(to: url)
    }

    func level(fixture: String, attribute: String) -> Double? {
        host.level(fixture: fixture, attribute: attribute)
    }

    func owner(fixture: String, attribute: String) -> String? {
        host.owner(fixture: fixture, attribute: attribute)
    }

    func advance(_ seconds: Double) {
        host.advance(by: seconds)
        publishNow()
    }

    func outputUniverses() -> [Int: [UInt8]] {
        host.outputUniverses()
    }

    func perform(_ body: (Engine) throws -> Void) {
        do {
            try host.command(body)
        } catch {
            alertText = "\(error)"
        }
        publishNow()
    }

    @discardableResult
    private func replace(_ copy: Show) -> Bool {
        guard !locked else { return false }
        do {
            try host.install(copy)
            show = copy
            lastGood = copy
            status = Self.outputSummary(copy)
            markDirty()
            publishNow()
            return true
        } catch {
            alertText = "\(error)"
            return false
        }
    }

    private func scheduleRebuild() {
        rebuildItem?.cancel()
        let item = DispatchWorkItem { [weak self] in self?.commitRebuild() }
        rebuildItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2, execute: item)
    }

    private func commitRebuild() {
        do {
            try host.install(show)
            lastGood = show
            status = Self.outputSummary(show)
            if show.settings.oscPort != oscPort {
                oscPort = show.settings.oscPort
                osc.start(port: oscPort)
            }
            publishNow()
        } catch {
            show = lastGood
            alertText = "\(error)"
            publishNow()
        }
    }

    private func publishNow() {
        apply(host.currentFrame())
    }

    private func apply(_ frame: EngineHost.Frame) {
        if snapshot != frame.snapshot { snapshot = frame.snapshot }
        if looks != frame.looks { looks = frame.looks }
        if rendered != frame.rendered { rendered = frame.rendered }
        if dmxUniverses != frame.dmxUniverses { dmxUniverses = frame.dmxUniverses }
        if stack != frame.stack { stack = frame.stack }
        if programmerOn != frame.programmerOn { programmerOn = frame.programmerOn }
        if learningText != frame.learning { learningText = frame.learning }
        if let error = frame.outputError, !error.isEmpty, status != error {
            status = error
        }
        if frame.midi != show.midi {
            show.midi = frame.midi
            if persist { markDirty() }
        }
    }

    private func selectDefaults() {
        if selectedFixtureIDs.isEmpty, let first = show.fixtures.first(where: { $0.id == "fw1" }) ?? show.fixtures.first {
            selectedFixtureIDs = [first.id]
        }
        if selectedPlaybackID == nil {
            selectedPlaybackID = show.playbacks.first { $0.button == .go }?.id ?? show.playbacks.first?.id
        }
        if selectedCueID == nil {
            selectedCueID = selectedPlayback?.cueIDs.first
        }
    }

    private func markDirty() {
        guard persist else { return }
        saveItem?.cancel()
        let item = DispatchWorkItem { [weak self] in self?.autosave() }
        saveItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8, execute: item)
    }

    private func autosave() {
        guard persist else { return }
        let url = fileURL ?? ShowFile.autosaveURL
        write(to: url, quiet: fileURL == nil)
        if fileURL == nil {
            UserDefaults.standard.set(url.path, forKey: Self.lastPathKey)
        }
    }

    func saveACopy() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "\(slugFile(show.name)) copy.json"
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        write(to: url)
    }

    private func write(to url: URL, quiet: Bool = false) {
        do {
            if FileManager.default.fileExists(atPath: url.path) {
                let folder = url.deletingLastPathComponent().appendingPathComponent("Backups", isDirectory: true)
                try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                let stamp = ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")
                let backup = folder.appendingPathComponent("\(url.deletingPathExtension().lastPathComponent)-\(stamp).json")
                try? FileManager.default.copyItem(at: url, to: backup)
            }
            try ShowFile.write(show, to: url)
            if !quiet { status = "Saved \(url.lastPathComponent)" }
        } catch {
            alertText = "Could not save: \(error)"
        }
    }

    private func slugFile(_ text: String) -> String {
        let slug = FixtureMath.slug(text)
        return slug == "item" ? "show" : slug
    }

    private static func outputSummary(_ show: Show) -> String {
        let plan = DeskOutput.plan(show.settings)
        if case .simulated(let reason) = plan { return reason }
        let base: String
        switch show.settings.outputProtocol {
        case .loopback:
            base = "Output loopback — no network DMX"
        case .artnet:
            base = "Art-Net \(show.settings.outputHost):\(ArtNet.port)"
        case .sacn:
            base = show.settings.sacnMulticast ? "sACN multicast" : "sACN \(show.settings.outputHost):\(SACN.port)"
        }
        switch show.settings.visualizer {
        case .none:
            return base
        case .artnet:
            return base + " · visualizer Art-Net \(show.settings.visualizerHost)"
        case .sacn:
            return base + " · visualizer sACN \(show.settings.visualizerHost)"
        }
    }

    func definedCount(_ attribute: String) -> Int {
        host.programmerDefined(attribute, fixtures: selectedFixtureIDs)
    }

    func clearAttribute(_ attribute: String) {
        for id in selectedFixtureIDs {
            host.clearProgrammer(fixture: id, attribute: attribute)
        }
        publishNow()
    }

    func setGroupMaster(_ id: String, _ value: Double, commit: Bool) {
        host.setGroupMaster(id, value)
        guard commit else { return }
        edit { show in
            guard let index = show.groups.firstIndex(where: { $0.id == id }) else { return }
            show.groups[index].master = min(1, max(0, value))
        }
    }

    func setFrameLevel(_ id: String, _ value: Double, commit: Bool) {
        host.setFrameLevel(id, value)
        guard commit else { return }
        edit { show in
            for page in show.pages.indices {
                guard let index = show.pages[page].frames.firstIndex(where: { $0.id == id }) else { continue }
                show.pages[page].frames[index].level = min(1, max(0, value))
            }
        }
    }

    func ensureLiveBoard() {
        edit { show in
            show = LiveLayout.ensuring(show)
        }
    }

    func addLiveControl(name: String, kind: String, presetID: String?, x: Double, y: Double) {
        guard let pageID = currentPage?.id else { return }
        edit { show in
            let drop = presetID.map { LiveLayout.Drop.preset($0) }
            LiveLayout.insert(drop: drop, kind: kind, name: name, x: x, y: y, pageID: pageID, into: &show)
        }
        status = "Added \(name)"
    }

    func addLiveDrop(_ drop: LiveLayout.Drop, x: Double, y: Double) {
        guard let pageID = currentPage?.id else { return }
        edit { show in
            LiveLayout.insert(drop: drop, kind: nil, name: nil, x: x, y: y, pageID: pageID, into: &show)
        }
        status = "Added a button"
    }

    func assignLiveDrop(_ drop: LiveLayout.Drop, to frameID: String) {
        edit { show in
            LiveLayout.assign(drop, to: frameID, in: &show)
        }
    }

    /// Raises a board fader and turns its cue on the first time it leaves zero.
    func setBoardFader(_ id: String, _ value: Double) {
        let clamped = min(1, max(0, value))
        let row = snapshot?.playbacks.first { $0.id == id }
        let quiet = row?.active != true || row?.releasing == true
        setFader(id, clamped)
        if clamped > 0.004 && quiet {
            press(id, down: true)
        }
    }

    func moveLiveFrame(_ id: String, x: Double, y: Double) {
        edit { show in
            for page in show.pages.indices {
                guard let index = show.pages[page].frames.firstIndex(where: { $0.id == id }) else { continue }
                let among = LiveLayout.visible(on: show.pages[page].id, pages: show.pages)
                show.pages[page].frames[index] = LiveLayout.moved(show.pages[page].frames[index], x: x, y: y, among: among)
            }
        }
    }

    func resizeLiveFrame(_ id: String, width: Double, height: Double) {
        edit { show in
            for page in show.pages.indices {
                guard let index = show.pages[page].frames.firstIndex(where: { $0.id == id }) else { continue }
                var item = LiveLayout.resized(show.pages[page].frames[index], width: width, height: height)
                let among = LiveLayout.visible(on: show.pages[page].id, pages: show.pages)
                item = LiveLayout.adoptSection(item, among: among)
                show.pages[page].frames[index] = item
            }
        }
    }

    func duplicateLiveFrame(_ id: String) {
        edit { show in
            for page in show.pages.indices {
                guard let index = show.pages[page].frames.firstIndex(where: { $0.id == id }) else { continue }
                var copy = show.pages[page].frames[index]
                copy.id = FixtureMath.uniqueID(copy.id, taken: Set(show.pages.flatMap(\.frames).map(\.id)))
                copy.x = LiveBoardMath.snap(copy.x + 16)
                copy.y = LiveBoardMath.snap(copy.y + 16)
                copy.title += " copy"
                if let playbackID = copy.playbackID, let playback = show.playbacks.first(where: { $0.id == playbackID }) {
                    let cueID = FixtureMath.uniqueID("cue", taken: Set(show.cues.map(\.id)))
                    let newPlayback = FixtureMath.uniqueID("pb", taken: Set(show.playbacks.map(\.id)))
                    if let cue = show.cues.first(where: { playback.cueIDs.contains($0.id) }) {
                        var cueCopy = cue
                        cueCopy.id = cueID
                        cueCopy.name = copy.title
                        show.cues.append(cueCopy)
                    }
                    var playbackCopy = playback
                    playbackCopy.id = newPlayback
                    playbackCopy.name = copy.title
                    playbackCopy.cueIDs = [cueID]
                    show.playbacks.append(playbackCopy)
                    copy.playbackID = newPlayback
                    show.pages[page].playbackIDs.append(newPlayback)
                }
                show.pages[page].frames.append(copy)
            }
        }
    }

    func deleteLiveFrame(_ id: String) {
        edit { show in
            for page in show.pages.indices {
                show.pages[page].frames.removeAll { $0.id == id }
            }
        }
    }

    func updateLiveFrame(_ id: String, _ body: (inout LiveFrame, inout Show) -> Void) {
        edit { show in
            for page in show.pages.indices {
                guard let index = show.pages[page].frames.firstIndex(where: { $0.id == id }) else { continue }
                var item = show.pages[page].frames[index]
                body(&item, &show)
                if let page = show.pages.indices.first(where: { show.pages[$0].frames.contains { $0.id == id } }),
                   let index = show.pages[page].frames.firstIndex(where: { $0.id == id }) {
                    show.pages[page].frames[index] = item
                }
            }
        }
    }

    func addPage(named name: String) {
        let id = (show.pages.map(\.id).max() ?? 0) + 1
        edit { show in
            show.pages.append(Page(id: id, name: name, playbackIDs: []))
        }
        setPage(id)
    }

    func renamePage(_ id: Int, name: String) {
        edit { show in
            guard let index = show.pages.firstIndex(where: { $0.id == id }) else { return }
            show.pages[index].name = name
        }
    }

    func setPagePriority(_ id: Int, _ priority: Int) {
        edit { show in
            guard let index = show.pages.firstIndex(where: { $0.id == id }) else { return }
            show.pages[index].priority = priority
        }
    }

    func movePage(_ id: Int, up: Bool) {
        edit { show in
            guard let index = show.pages.firstIndex(where: { $0.id == id }) else { return }
            let destination = up ? index - 1 : index + 1
            guard show.pages.indices.contains(destination) else { return }
            show.pages.swapAt(index, destination)
        }
    }

    func deletePage(_ id: Int) {
        guard show.pages.count > 1 else { return }
        edit { show in
            show.pages.removeAll { $0.id == id }
        }
        if currentPage?.id == id, let first = show.pages.first {
            setPage(first.id)
        }
    }

    private func writeImportLog(_ report: ImportReport) {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("Lighting", isDirectory: true)
        guard let directory else { return }
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent("Import Log.txt")
        try? report.logText.write(to: url, atomically: true, encoding: .utf8)
    }

    private static func flagValue(_ arguments: [String], name: String) -> String? {
        LaunchArgs.value(arguments, name)
    }

    private static func flagDirectory(_ arguments: [String], name: String) -> URL? {
        LaunchArgs.value(arguments, name).map { URL(fileURLWithPath: $0, isDirectory: true) }
    }
    
    func beginEditPreset(_ id: String) {
        // Clear the programmer
        host.clearProgrammer()
        
        // Find the preset to edit
        guard let preset = show.presets.first(where: { $0.id == id }) else { return }
        
        // Load preset values into the programmer
        for (fixtureID, attributes) in preset.fixtureValues {
            for (attribute, cell) in attributes {
                if !cell.release {
                    host.setProgrammer(fixtures: [fixtureID], attribute: attribute, value: cell.value)
                }
            }
        }
        
        // Set editing state
        editingPresetID = id
    }
    
    func updateEditedPreset() {
        guard let presetID = editingPresetID else { return }
        
        // Get current programmer values
        let programmerSnapshot = host.programmerSnapshot()
        
        // Find the preset to update
        guard let presetIndex = show.presets.firstIndex(where: { $0.id == presetID }) else { return }
        
        // Update the preset with new values from programmer
        let updatedPreset = PresetEdit.updated(preset: show.presets[presetIndex], programmer: programmerSnapshot)
        
        // Save the updated preset
        edit { show in
            show.presets[presetIndex] = updatedPreset
        }
        
        // Clear programmer and editing state
        host.clearProgrammer()
        editingPresetID = nil
    }
    
    /// Writes the programmer into a palette preset. Update overwrites what the programmer touches; merge only adds what the preset lacks.
    func writeProgrammer(toPreset id: String, mode: StoreMode) {
        guard !locked else { return }
        do {
            let updated = try PresetUpdate.update(show: show, presetID: id, programmer: host.programmerSnapshot(), mode: mode)
            edit { $0 = updated }
            status = mode == .merge ? "Merged the programmer into the preset" : "Updated the preset from the programmer"
        } catch {
            status = "\(error)"
        }
    }
    
    func cancelEditPreset() {
        // Clear programmer and editing state
        host.clearProgrammer()
        editingPresetID = nil
    }
}
