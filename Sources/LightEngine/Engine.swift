import Foundation

public struct PlaybackSnapshot: Codable, Equatable {
    public var id: String
    public var name: String
    public var active: Bool
    public var releasing: Bool
    public var fader: Double
    public var priority: Int
    public var cueNumber: Int?
    public var cueID: String?
    public var cueName: String?
    public var fadeProgress: Double
    public var exclusiveGroup: String?
}

public struct EngineSnapshot: Codable, Equatable {
    public var time: Double
    public var grandMaster: Double
    public var blackout: Bool
    public var page: Int?
    public var playbacks: [PlaybackSnapshot]
}

public final class StateStream {
    public private(set) var latest: EngineSnapshot?
    private var subscribers: [UUID: (EngineSnapshot) -> Void] = [:]

    public init() {}

    @discardableResult
    public func subscribe(_ body: @escaping (EngineSnapshot) -> Void) -> UUID {
        let id = UUID()
        subscribers[id] = body
        if let latest { body(latest) }
        return id
    }

    public func unsubscribe(_ id: UUID) {
        subscribers.removeValue(forKey: id)
    }

    func publish(_ snapshot: EngineSnapshot) {
        latest = snapshot
        for body in subscribers.values {
            body(snapshot)
        }
    }
}

/// Headless lighting engine. Call `tick()` at about 44 Hz from the host, or
/// drive `time` yourself in tests. The engine does not sleep.
public final class Engine {
    public let show: Show
    public var output: DMXOutput
    public var time: Double = 0
    public private(set) var grandMaster: Double = 1
    public private(set) var blackout = false
    public private(set) var currentPage: Int?
    public private(set) var programmerEnabled = false
    public private(set) var universes: [Int: [UInt8]] = [:]
    /// Last rendered stage picture and DMX buffers. Nil until the first render.
    public private(set) var rendered: RenderedFrame?
    public let stream = StateStream()
    public let triggers: TriggerRouter

    let index: ShowIndex
    private var runtimes: [String: PlaybackRuntime] = [:]
    private var midiFeedbackSent: [String: Double] = [:]
    private var nextSerial = 0
    private var programmerValues: [FixtureAttribute: Double] = [:]
    private var parked: [FixtureAttribute: Double] = [:]
    private var effects: [Effect] = []
    private var lastPreSafety: [FixtureAttribute: Double] = [:]
    private var lastFinal: [FixtureAttribute: Double] = [:]
    private var lastOwners: [FixtureAttribute: String] = [:]
    private var finalLevels: [FixtureAttribute: Double] = [:]
    private var hasRendered = false
    private var pendingLinks: [PendingLink] = []
    /// Owner id for programmer values. The stage view draws this as its own outline.
    public static let programmerOwnerID = "@programmer"
    /// Owner id for parked attributes.
    public static let parkOwnerID = "@park"
    /// Owner id for a spatial effect being previewed. Its levels go out with the rest of the DMX.
    public static let previewOwnerID = "@preview"
    private let programmerPriority = 1_000_000
    private var spatialPreview: CueEffect?
    private var hotkeys = HotkeyRouter()
    /// Last group a hotkey selected. The app reads this to highlight the stage.
    public private(set) var hotkeyGroupID: String?
    public private(set) var blind = false
    public private(set) var freeze = false
    /// Live effect pad output layer. Off by default (PadOutputLayer.enabled == false).
    public private(set) var padLayer = PadOutputLayer(fixtureIDs: [])
    public private(set) var soloFixtures: Set<String> = []
    public private(set) var identifyFixtures: Set<String> = []
    public private(set) var tapBPM: Double = 120
    /// Physical fader bank on the current page, 0-based. Set with setFaderBank(_:size:).
    public private(set) var faderBank = 0
    public private(set) var controlLog: [ControlLogLine] = []
    public private(set) var dmxIn: [Int: [UInt8]] = [:]
    public private(set) var learnedDMX: (universe: Int, address: Int)?
    public var learningDMX = false
    /// App lock. While locked, lockedPress ignores controls that require an unlocked app.
    public private(set) var appLocked = false
    private var cueModifiers: [String: LookModifier] = [:]
    private var livePresets: [String: [FixtureAttribute: Double]] = [:]
    private var sequencePlayers: [String: SequencePlayer] = [:]
    private var goGuards: [String: GoProtect] = [:]
    /// Seconds during which a second protected GO on the same playback is ignored. 0 = off.
    public var goProtectWindow: Double = 0
    private var pickupPicked: [String: Bool] = [:]
    private var pickupLast: [String: Double] = [:]
    private var midiButtonSent: [String: Bool] = [:]
    public var tempo: TempoClock
    public var syncTempo: Bool
    public var tempoReferenceBPM: Double
    /// Last OS2L (VirtualDJ) state. A beat with a BPM above 0 also sets tapBPM.
    public private(set) var os2l = OS2LState()

    public init(show: Show, output: DMXOutput = LoopbackOutput()) throws {
        self.show = show
        self.output = output
        index = try ShowIndex(show)
        triggers = TriggerRouter(midi: show.midi)
        for playback in show.playbacks {
            let runtime = PlaybackRuntime()
            runtime.fader = clamp01(playback.fader)
            runtimes[playback.id] = runtime
        }
        lastPreSafety = index.defaults
        lastFinal = index.defaults
        currentPage = show.pages.first?.id
        hotkeys = HotkeyRouter(bindings: show.hotkeys, locked: show.hotkeysLocked)
        tapBPM = show.tapBPM
        tempo = TempoClock(bpm: show.tapBPM, kind: TempoClock.Kind(rawValue: show.settings.tempoSource) ?? .tap)
        syncTempo = show.settings.syncTempo
        tempoReferenceBPM = show.settings.tempoReferenceBPM > 0 ? show.settings.tempoReferenceBPM : 120
    }

    public func setHotkeys(_ bindings: [HotkeyBinding], locked: Bool) {
        hotkeys.replace(bindings, locked: locked)
    }

    public func learnHotkey(_ request: HotkeyLearn) {
        hotkeys.learn(request)
    }

    public func cancelHotkeyLearn() {
        hotkeys.cancelLearn()
    }

    public func hotkeyConflicts() -> [HotkeyConflict] {
        hotkeys.conflicts()
    }

    public var hotkeyLearning: HotkeyLearn? { hotkeys.learning }

    public struct HotkeyEventResult: Equatable {
        public var commands: [TriggerCommand]
        public var bindings: [HotkeyBinding]
        public var learned: Bool
        public var learning: Bool
    }

    /// Learn mode stores the chord and does not fire it. A locked map still fires keys.
    public func handleHotkey(_ chord: HotkeyChord, down: Bool) throws -> HotkeyEventResult {
        if hotkeys.capture(.key(chord), down: down) {
            return HotkeyEventResult(commands: [], bindings: hotkeys.bindings, learned: true, learning: false)
        }
        let commands = hotkeys.commands(for: chord, down: down, page: currentPage)
        for command in commands {
            try perform(command)
        }
        return HotkeyEventResult(commands: commands, bindings: hotkeys.bindings, learned: false, learning: hotkeys.learning != nil)
    }

    /// Release every other running playback, then go this one.
    public func swap(_ id: String) throws {
        for other in show.playbacks where other.id != id {
            if runtimes[other.id]?.active == true {
                beginRelease(other.id, duration: 0)
            }
        }
        try go(id)
    }

    public func runCueLinks(_ cueID: String) throws {
        guard index.cues[cueID] != nil else { throw LightError("Unknown cue \(cueID)") }
        fireCueLinks(cueID, when: .activate, chain: [])
        render()
    }

    public func recallPreset(_ id: String) throws {
        guard let preset = show.presets.first(where: { $0.id == id }) else {
            throw LightError("Unknown preset \(id)")
        }
        let lookup = Dictionary(uniqueKeysWithValues: show.groups.map { ($0.id, $0) })
        var written: [FixtureAttribute: Double] = [:]
        func write(fixture: String, attribute: String, value: Double) {
            let key = FixtureAttribute(fixture: fixture, attribute: attribute)
            guard index.slots[key] != nil else { return }
            let clamped = clamp01(value)
            programmerValues[key] = clamped
            written[key] = clamped
        }
        for (groupID, attributes) in preset.groupValues {
            guard let group = lookup[groupID] else { continue }
            for member in GroupMath.orderedMembers(group, groups: lookup) {
                for (attribute, cell) in attributes where !cell.release {
                    write(fixture: member, attribute: attribute, value: cell.value)
                }
            }
        }
        for (fixtureID, attributes) in preset.fixtureValues {
            for (attribute, cell) in attributes where !cell.release {
                write(fixture: fixtureID, attribute: attribute, value: cell.value)
            }
        }
        if preset.live {
            if let group = preset.exclusiveGroup {
                for other in show.presets where other.id != preset.id && other.exclusiveGroup == group {
                    livePresets.removeValue(forKey: other.id)
                }
            }
            livePresets[preset.id] = written
        }
        programmerEnabled = true
        render()
    }

    /// A preset's resolved values without side effects.
    public func presetValues(_ id: String) -> [FixtureAttribute: Double] {
        guard let preset = show.presets.first(where: { $0.id == id }) else {
            return [:]
        }
        let lookup = Dictionary(uniqueKeysWithValues: show.groups.map { ($0.id, $0) })
        var result: [FixtureAttribute: Double] = [:]
        func write(fixture: String, attribute: String, value: Double) {
            let key = FixtureAttribute(fixture: fixture, attribute: attribute)
            guard index.slots[key] != nil else { return }
            result[key] = clamp01(value)
        }
        for (groupID, attributes) in preset.groupValues {
            guard let group = lookup[groupID] else { continue }
            for member in GroupMath.orderedMembers(group, groups: lookup) {
                for (attribute, cell) in attributes where !cell.release {
                    write(fixture: member, attribute: attribute, value: cell.value)
                }
            }
        }
        for (fixtureID, attributes) in preset.fixtureValues {
            for (attribute, cell) in attributes where !cell.release {
                write(fixture: fixtureID, attribute: attribute, value: cell.value)
            }
        }
        return result
    }

    /// Puts a preset on the palette layer, above cues and under Design overrides.
    public func activatePalette(_ id: String) throws {
        guard let preset = show.presets.first(where: { $0.id == id }) else {
            throw LightError("Unknown preset \(id)")
        }
        if livePresets[id] != nil {
            livePresets.removeValue(forKey: id)
            render()
            return
        }
        let lookup = Dictionary(uniqueKeysWithValues: show.groups.map { ($0.id, $0) })
        var written: [FixtureAttribute: Double] = [:]
        func write(fixture: String, attribute: String, value: Double) {
            let key = FixtureAttribute(fixture: fixture, attribute: attribute)
            guard index.slots[key] != nil else { return }
            written[key] = clamp01(value)
        }
        for (groupID, attributes) in preset.groupValues {
            guard let group = lookup[groupID] else { continue }
            for member in GroupMath.orderedMembers(group, groups: lookup) {
                for (attribute, cell) in attributes where !cell.release {
                    write(fixture: member, attribute: attribute, value: cell.value)
                }
            }
        }
        for (fixtureID, attributes) in preset.fixtureValues {
            for (attribute, cell) in attributes where !cell.release {
                write(fixture: fixtureID, attribute: attribute, value: cell.value)
            }
        }
        if let group = preset.exclusiveGroup {
            for other in show.presets where other.id != preset.id && other.exclusiveGroup == group {
                livePresets.removeValue(forKey: other.id)
            }
        }
        livePresets[id] = written
        render()
    }

    public func paletteIsActive(_ id: String) -> Bool {
        livePresets[id] != nil
    }

    public func setEffectRunning(_ id: String, _ on: Bool) {
        if on {
            let effect = show.cues.lazy.flatMap(\.effects).first { $0.id == id }
                ?? show.presets.lazy.flatMap(\.effects).first { $0.id == id }
            if let effect { setSpatialPreview(effect) }
        } else if spatialPreview?.id == id {
            setSpatialPreview(nil)
        }
    }

    // MARK: Clock

    public func start() throws {
        let startup = show.playbacks.filter(\.activateAtStartup).sorted { $0.priority < $1.priority }
        if startup.isEmpty {
            render()
            return
        }
        for playback in startup where !playback.cueIDs.isEmpty {
            try beginCue(playback, index: 0, instant: false)
        }
    }

    public func tick() {
        if tempo.kind == .link, tempo.link.isRunning, tempo.link.bpm > 0 {
            tapBPM = min(300, max(20, tempo.link.bpm))
        } else if tempo.kind == .midiClock, tempo.midiClock.hasTempo {
            tapBPM = tempo.midiClock.bpm
        }
        fireDueLinks()
        advanceHolds()
        advanceSequences()
        render()
    }

    // MARK: Playback

    public func go(_ id: String) throws {
        try go(id, chain: [])
    }

    @discardableResult public func protectedGo(_ id: String) throws -> Bool {
        _ = try requirePlayback(id)
        if goProtectWindow <= 0 { 
            try go(id)
            return true
        }
        var g = goGuards[id] ?? GoProtect(window: goProtectWindow)
        let ok = g.press(at: time)
        goGuards[id] = g
        if ok { try go(id) }
        return ok
    }

    public func back(_ id: String) throws {
        try back(id, chain: [])
    }

    /// Cue numbers are 1-based, the way they are on a console.
    /// Pass `links: false` when restoring a cue that is already running, so its macros do not fire again.
    public func goto(_ id: String, cue number: Int, links: Bool = true) throws {
        let playback = try requirePlayback(id)
        guard number >= 1, number <= playback.cueIDs.count else {
            throw LightError("Playback \(id) has no cue \(number)")
        }
        try beginCue(playback, index: number - 1, instant: false, links: links)
    }

    public func release(_ id: String) throws {
        _ = try requirePlayback(id)
        beginRelease(id)
        render()
    }

    public func setFader(_ id: String, _ value: Double) throws {
        _ = try requirePlayback(id)
        runtimes[id]!.fader = clamp01(value)
        render()
    }

    public func pagePlaybackIDs() -> [String] {
        guard let currentPageID = currentPage,
              let page = show.pages.first(where: { $0.id == currentPageID }) else {
            return []
        }
        return page.playbackIDs
    }

    @discardableResult public func setFaderBank(_ bank: Int, size: Int = 8) -> String {
        let total = pagePlaybackIDs().count
        let count = FaderBank.bankCount(total: total, size: size)
        faderBank = min(max(bank, 0), max(0, count - 1))
        return FaderBank.label(bank: faderBank, size: size, total: total)
    }

    @discardableResult public func bankFader(_ fader: Int, value: Double, size: Int = 8) throws -> String? {
        let ids = pagePlaybackIDs()
        guard let i = FaderBank.playbackIndex(fader: fader, bank: faderBank, size: size, total: ids.count) else {
            return nil
        }
        try setFader(ids[i], value)
        return ids[i]
    }

    @discardableResult public func bankFaderPickup(_ fader: Int, value: Double, size: Int = 8, threshold: Double = 0.02) throws -> String? {
        let ids = pagePlaybackIDs()
        guard let i = FaderBank.playbackIndex(fader: fader, bank: faderBank, size: size, total: ids.count) else {
            return nil
        }
        let id = ids[i]
        let current = clamp01(value)
        let target = runtimes[id]?.fader ?? 0
        let previous = pickupLast[id] ?? current
        pickupLast[id] = current
        
        let picked = FaderPickup.accept(picked: pickupPicked[id] ?? false, previous: previous, current: current, target: target, threshold: threshold)
        pickupPicked[id] = picked
        
        if !picked {
            return nil
        }
        
        try setFader(id, current)
        return id
    }

    public func resetFaderPickup() {
        pickupPicked = [:]
        pickupLast = [:]
    }

    public func toggle(_ id: String) throws {
        try toggle(id, chain: [], cueIndex: nil)
        render()
    }

    public func flash(_ id: String, down: Bool) throws {
        let playback = try requirePlayback(id)
        let runtime = runtimes[id]!
        if down {
            if !runtime.flashHeld {
                runtime.wasActiveBeforeFlash = runtime.active && !runtime.releasing
            }
            runtime.flashHeld = true
            if !runtime.active || runtime.releasing || runtime.cueIndex == nil {
                try beginCue(playback, index: runtime.cueIndex ?? 0, instant: true)
            } else {
                render()
            }
        } else {
            let restore = runtime.wasActiveBeforeFlash
            runtime.flashHeld = false
            if restore {
                render()
            } else {
                beginRelease(id, duration: 0)
                render()
            }
        }
    }

    public func temp(_ id: String, down: Bool) throws {
        let playback = try requirePlayback(id)
        let runtime = runtimes[id]!
        if down {
            runtime.tempHeld = true
            if !runtime.active || runtime.releasing {
                try beginCue(playback, index: runtime.cueIndex ?? 0, instant: false)
            } else {
                render()
            }
        } else if runtime.tempHeld {
            runtime.tempHeld = false
            beginRelease(id)
            render()
        }
    }

    public func press(_ id: String, down: Bool) throws {
        let playback = try requirePlayback(id)
        if down {
            if playback.button == .toggle, keepsOneButton(id) { return }
            let fade = playback.cueIDs.first.flatMap { index.cues[$0]?.fadeIn } ?? 0
            for sibling in LiveBoardMath.siblings(of: id, in: tiles(on: currentPage)) {
                beginRelease(sibling, duration: fade)
            }
        }
        switch playback.button {
        case .go:
            if down { try go(id) }
        case .toggle:
            if down { try toggle(id) }
        case .flash:
            try flash(id, down: down)
        case .temp:
            try temp(id, down: down)
        }
    }

    public func lockApp() {
        appLocked = true
        log("Locked")
    }
    
    @discardableResult public func unlockApp(pin: String, storedPIN: String) -> Bool {
        if !LockRules.pinMatches(pin, storedPIN) {
            return false
        }
        appLocked = false
        log("Unlocked")
        return true
    }
    
    @discardableResult public func lockedPress(_ id: String, down: Bool, requiresUnlocked: Bool) throws -> Bool {
        if !LockRules.canTrigger(appLocked: appLocked, requiresUnlocked: requiresUnlocked) {
            return false
        }
        try press(id, down: down)
        return true
    }

    public func goCue(named raw: String) throws {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        var matches: [(Playback, Int)] = []
        for playback in show.playbacks {
            for (offset, cueID) in playback.cueIDs.enumerated() {
                guard let cue = index.cues[cueID] else { continue }
                if cue.name == name || cue.id == name {
                    matches.append((playback, offset))
                }
            }
        }
        if matches.isEmpty, let slash = name.firstIndex(of: "/") {
            let playbackName = String(name[..<slash])
            let cueName = String(name[name.index(after: slash)...])
            for playback in show.playbacks where playback.id == playbackName || playback.name == playbackName {
                for (offset, cueID) in playback.cueIDs.enumerated() {
                    guard let cue = index.cues[cueID] else { continue }
                    if cue.name == cueName || cue.id == cueName {
                        matches.append((playback, offset))
                    }
                }
            }
        }
        guard !matches.isEmpty else {
            throw LightError("No cue named \(name)")
        }
        for (playback, offset) in matches {
            try beginCue(playback, index: offset, instant: false)
        }
    }

    // MARK: Safety and programmer

    /// Play one spatial effect on top of the cues so the plot, the 3D stage, and the visualizer output can show it while it is edited.
    public func setSpatialPreview(_ effect: CueEffect?) {
        spatialPreview = effect
        render()
    }

    public func setBlackout(_ on: Bool) {
        blackout = on
        render()
    }

    public func setPadLayer(_ layer: PadOutputLayer) {
        padLayer = layer
        render()
    }

    /// Drives fixtures from effect pad cells, mapping cells to fixtures by stage-plot position.
    /// One fixture wins each cell. Intensity is HTP and color replaces when the cell is lit.
    public func setPadOutput(levels: [Double], colors: [PadRGB], cols: Int, rows: Int, master: Double = 1, writesColor: Bool = true, enabled: Bool = true) {
        setPadLayer(PadStageMap.layer(fixtures: show.fixtures, cols: cols, rows: rows, levels: levels, colors: colors, master: master, writesColor: writesColor, enabled: enabled))
    }

    /// Samples a finger-paint canvas at each fixture's stage position and merges that layer.
    /// Intensity is HTP. Color blends by the pad level. See `PadColorMix.blend`.
    public func setEffectPad(_ pad: EffectPad, enabled: Bool = true) {
        var layer = pad.outputLayer(fixtures: show.fixtures, room: PlotMath.room(show))
        layer.enabled = enabled
        setPadLayer(layer)
    }

    /// Preset ids currently recalled on the palette layer, in show order.
    public func activePaletteIDs() -> [String] {
        show.presets.map(\.id).filter { livePresets[$0] != nil }
    }

    /// Colors the effect pad should paint with: saved favorites, then live palette presets.
    public func activeShowPalette() -> [PadRGB] {
        ShowPalette.colors(favorites: show.settings.colorFavorites, presets: show.presets, activePresetIDs: Set(activePaletteIDs()))
    }

    public func setGrandMaster(_ value: Double) {
        grandMaster = clamp01(value)
        render()
    }

    public func setPage(_ id: Int) throws {
        if !show.pages.isEmpty && !show.pages.contains(where: { $0.id == id }) {
            throw LightError("Unknown page \(id)")
        }
        if let old = currentPage, old != id {
            let leaving = buttonPlaybacks(on: old).filter { !isPinned($0) }
            pageMemory[old] = leaving.filter { runtimes[$0]?.active == true && runtimes[$0]?.releasing != true }
            for playbackID in leaving {
                beginRelease(playbackID)
            }
            let remembered = show.settings.clearCuesOnPageChange ? [] : (pageMemory[id] ?? [])
            for playbackID in remembered {
                guard let playback = index.playbacks[playbackID] else { continue }
                let cueIndex = runtimes[playbackID]?.cueIndex ?? 0
                try beginCue(playback, index: cueIndex, instant: false)
            }
        }
        currentPage = id
        render()
    }

    private var pageMemory: [Int: [String]] = [:]

    private func tiles(on page: Int?) -> [LiveTile] {
        guard let page else { return [] }
        return LiveLayout.visible(on: page, pages: show.pages).compactMap { frame in
            guard frame.kind != "frame", let playbackID = frame.playbackID else { return nil }
            return LiveTile(
                id: frame.id,
                playbackID: playbackID,
                frame: frame.section,
                x: frame.x,
                y: frame.y,
                width: frame.width,
                height: frame.height,
                alwaysActive: frame.alwaysOneActive
            )
        }
    }

    private func buttonPlaybacks(on page: Int) -> [String] {
        tiles(on: page).map(\.playbackID)
    }

    private func isPinned(_ playbackID: String) -> Bool {
        show.pages.contains { page in
            page.frames.contains { $0.playbackID == playbackID && $0.pinned }
        }
    }

    private func keepsOneButton(_ id: String) -> Bool {
        let tiles = tiles(on: currentPage)
        let siblings = LiveBoardMath.siblings(of: id, in: tiles)
        let members = tiles.filter { $0.playbackID == id || siblings.contains($0.playbackID) }
        guard members.contains(where: \.alwaysActive) else { return false }
        let anotherOn = siblings.contains { runtimes[$0]?.active == true && runtimes[$0]?.releasing != true }
        return !anotherOn && runtimes[id]?.active == true
    }

    /// Ordered fixtures in a group, including nested groups. Empty when the group is unknown.
    public func fixtures(inGroup id: String) -> [String] {
        guard let group = index.groups[id] else { return [] }
        return GroupMath.orderedMembers(group, groups: index.groups)
    }

    /// Write one attribute across a group. Absolute replaces, relative adds, and fan spreads from the first fixture to the last.
    public func adjustGroup(_ id: String, attribute: String, change: GroupChange) throws {
        let members = fixtures(inGroup: id)
        guard !members.isEmpty else { throw LightError("Group \(id) has no fixtures") }
        var current: [String: Double] = [:]
        for fixture in members {
            let key = FixtureAttribute(fixture: fixture, attribute: attribute)
            current[fixture] = programmerValues[key] ?? finalLevels[key] ?? index.defaults[key] ?? 0
        }
        let next = GroupMath.adjust(members: members, change: change, current: current)
        for (fixture, value) in next {
            let key = FixtureAttribute(fixture: fixture, attribute: attribute)
            guard index.slots[key] != nil else { continue }
            programmerValues[key] = value
        }
        programmerEnabled = true
        render()
    }

    public func setProgrammer(fixture: String, attribute: String, value: Double) throws {
        let key = FixtureAttribute(fixture: fixture, attribute: attribute)
        guard index.slots[key] != nil else {
            throw LightError("\(fixture).\(attribute) is not patched")
        }
        programmerValues[key] = clamp01(value)
        render()
    }

    public func setProgrammerEnabled(_ enabled: Bool) {
        programmerEnabled = enabled
        render()
    }

    public func clearProgrammer() {
        programmerValues.removeAll()
        render()
    }

    public func clearProgrammer(fixture: String, attribute: String) {
        programmerValues.removeValue(forKey: FixtureAttribute(fixture: fixture, attribute: attribute))
        programmerEnabled = !programmerValues.isEmpty
        render()
    }

    public func setGroupMaster(_ id: String, _ value: Double) {
        groupMasterLive[id] = clamp01(value)
        render()
    }

    /// Live group-master level, or the level stored on the group when nothing has moved it. Nil when the group is unknown.
    public func groupMasterLevel(_ id: String) -> Double? {
        guard let group = show.groups.first(where: { $0.id == id }) else { return nil }
        return groupMasterLive[id] ?? group.master
    }

    public func setFrameLevel(_ id: String, _ value: Double) {
        frameLevelLive[id] = clamp01(value)
        render()
    }

    private var groupMasterLive: [String: Double] = [:]
    private var frameLevelLive: [String: Double] = [:]

    public func clearProgrammer(fixtures: Set<String>) {
        programmerValues = programmerValues.filter { !fixtures.contains($0.key.fixture) }
        render()
    }

    public func programmerSnapshot() -> [String: [String: Double]] {
        var values: [String: [String: Double]] = [:]
        for (key, value) in programmerValues {
            values[key.fixture, default: [:]][key.attribute] = value
        }
        return values
    }

    public func pasteProgrammer(_ values: [String: [String: Double]], onto fixtures: [String]) {
        let source = values.values.first ?? [:]
        for fixture in fixtures {
            for (attribute, value) in source {
                let key = FixtureAttribute(fixture: fixture, attribute: attribute)
                guard index.slots[key] != nil else { continue }
                programmerValues[key] = clamp01(value)
            }
        }
        programmerEnabled = true
        render()
    }

    public func captureSnapshot(fixtures: Set<String>, attributes: Set<String>? = nil) -> [String: [String: Double]] {
        return SnapshotPreset.capture(levels: finalLevels, fixtures: fixtures, attributes: attributes)
    }

    public func applySnapshot(_ snapshot: [String: [String: Double]]) {
        var levels: [FixtureAttribute: Double] = [:]
        SnapshotPreset.apply(snapshot, to: &levels)
        for (key, value) in levels {
            if index.slots[key] != nil {
                programmerValues[key] = clamp01(value)
            }
        }
        programmerEnabled = true
        render()
    }

    public func setBlind(_ on: Bool) {
        blind = on
        render()
    }

    public func setFreeze(_ on: Bool) {
        freeze = on
        render()
    }

    public func identify(_ id: String, on: Bool) {
        if on { identifyFixtures.insert(id) } else { identifyFixtures.remove(id) }
        render()
    }

    public func solo(_ ids: Set<String>, on: Bool) {
        soloFixtures = on ? ids : []
        render()
    }

    public func highlight(_ ids: Set<String>, on: Bool) {
        if !on {
            programmerValues = programmerValues.filter { !ids.contains($0.key.fixture) }
            render()
            return
        }
        for fixture in show.fixtures where ids.contains(fixture.id) {
            guard let type = index.types[fixture.typeID],
                  let mode = type.modes.first(where: { $0.id == fixture.modeID }) else { continue }
            for channel in mode.channels where !channel.gap {
                let key = FixtureAttribute(fixture: fixture.id, attribute: channel.attribute)
                guard index.slots[key] != nil else { continue }
                programmerValues[key] = channel.highlight ?? (channel.kind == .intensity || channel.kind == .color ? 1 : 0.5)
            }
        }
        programmerEnabled = true
        blind = false
        render()
    }

    public func tapTempo() -> Double {
        tapBPM = tempo.tap.tap(at: time)
        log("Tap \(Int(tapBPM.rounded())) BPM")
        return tapBPM
    }

    public func setTempoSource(_ kind: TempoClock.Kind) {
        tempo.kind = kind
    }

    public func setLinkTempo(bpm: Double, beat: Double, running: Bool) {
        tempo.link.set(bpm: bpm, beat: beat, running: running)
        if tempo.kind == .link, running {
            tapBPM = min(300, max(20, tempo.link.bpm))
        }
    }

    public func ingestMIDI(_ bytes: [UInt8]) {
        for voice in ConsoleParity.parseMIDI(bytes) {
            log("MIDI \(voice)")
            switch voice {
            case .note(let channel, let note, let velocity, let on):
                _ = try? handleMIDI(channel: channel, note: note, velocity: velocity, noteOn: on)
            case .control(let channel, let controller, let value):
                _ = try? handleMIDIControl(channel: channel, controller: controller, value: value)
            case .clock:
                tempo.midiClock.pulse(at: time)
                if tempo.kind != .link, tempo.midiClock.hasTempo {
                    tapBPM = tempo.midiClock.bpm
                }
            case .start:
                tempo.midiClock.start(at: time)
            case .stop:
                tempo.midiClock.stop()
            case .program(let channel, let program):
                try? handleProgramChange(channel: channel, program: program)
            case .pitch:
                break
            }
        }
    }

    @discardableResult public func ingestOS2L(_ event: OS2LEvent) -> Bool {
        let beat = OS2LRouter.apply(event, to: &os2l)
        if beat && os2l.bpm > 0 {
            tapBPM = min(300, max(20, os2l.bpm))
        }
        return beat
    }
    
    @discardableResult public func ingestOS2L(text: String) -> Bool {
        guard let event = OS2L.parse(text) else { return false }
        _ = ingestOS2L(event)
        return true
    }

    public func observeDMX(universe: Int, slots: [UInt8]) {
        let previous = dmxIn[universe] ?? []
        dmxIn[universe] = slots
        log("DMX in universe \(universe)")
        guard learningDMX else { return }
        for index in slots.indices where slots[index] > 0 && (index >= previous.count || previous[index] != slots[index]) {
            learnedDMX = (universe, index + 1)
            learningDMX = false
            log("DMX learn U\(universe).\(index + 1)")
            break
        }
    }

    public func startSequence(_ id: String) throws {
        guard let sequence = show.sequences.first(where: { $0.id == id }), let first = sequence.steps.first else {
            throw LightError("Unknown sequence \(id)")
        }
        if let group = sequence.exclusiveGroup {
            for other in show.sequences where other.id != id && other.exclusiveGroup == group {
                sequencePlayers.removeValue(forKey: other.id)
            }
        }
        sequencePlayers[id] = SequencePlayer(index: 0, nextAt: time + max(0.05, first.hold), startedAt: time)
        try recallPreset(first.presetID)
        log("Sequence \(id)")
    }

    private func log(_ text: String) {
        controlLog.append(ControlLogLine(time: time, text: text))
        if controlLog.count > 80 { controlLog.removeFirst(controlLog.count - 80) }
    }

    public func park(fixture: String, attribute: String, value: Double?) throws {
        let key = FixtureAttribute(fixture: fixture, attribute: attribute)
        guard index.slots[key] != nil else {
            throw LightError("\(fixture).\(attribute) is not patched")
        }
        if let value {
            parked[key] = clamp01(value)
        } else {
            parked.removeValue(forKey: key)
        }
        render()
    }

    public func setEffect(_ effect: Effect) {
        effects.removeAll { $0.id == effect.id }
        effects.append(effect)
        render()
    }

    public func removeEffect(_ id: String) {
        effects.removeAll { $0.id == id }
        render()
    }

    // MARK: Triggers

    @discardableResult
    public func handleMIDI(channel: Int, note: Int, velocity: Int, noteOn: Bool) throws -> HotkeyEventResult {
        if hotkeys.capture(.midiNote(channel: channel, number: note), down: noteOn) {
            return HotkeyEventResult(commands: [], bindings: hotkeys.bindings, learned: true, learning: false)
        }
        var commands = hotkeys.commands(matching: .midiNote(channel: channel, number: note), down: noteOn, value: nil)
        for command in commands { try perform(command) }
        let event = MIDIEvent(channel: channel, note: note, velocity: velocity, noteOn: noteOn)
        for command in triggers.commands(for: event, page: currentPage) {
            try perform(command)
            commands.append(command)
        }
        if commands.isEmpty, show.settings.liveTriggerScheme, channel == 16,
           let action = LiveTriggerMIDI.decode([noteOn ? 0x9F : 0x8F, UInt8(clamping: note), UInt8(clamping: noteOn ? max(1, velocity) : 0)]) {
            for command in liveTriggerCommands(action) {
                try perform(command)
                commands.append(command)
            }
        }
        return HotkeyEventResult(commands: commands, bindings: hotkeys.bindings, learned: false, learning: hotkeys.learning != nil)
    }

    @discardableResult
    public func handleMIDIControl(channel: Int, controller: Int, value: Int) throws -> HotkeyEventResult {
        if triggers.learning != nil {
            let learned = triggers.commands(forControlChange: channel, controller: controller, value: value, page: currentPage)
            for command in learned { try perform(command) }
            return HotkeyEventResult(commands: learned, bindings: hotkeys.bindings, learned: false, learning: false)
        }
        let down = value > 0
        if hotkeys.capture(.midiCC(channel: channel, number: controller), down: true) {
            return HotkeyEventResult(commands: [], bindings: hotkeys.bindings, learned: true, learning: false)
        }
        let scaled = Double(value) / 127
        var commands = hotkeys.commands(matching: .midiCC(channel: channel, number: controller), down: down, value: scaled)
        for command in commands { try perform(command) }
        for command in triggers.commands(forControlChange: channel, controller: controller, value: value, page: currentPage) {
            try perform(command)
            commands.append(command)
        }
        return HotkeyEventResult(commands: commands, bindings: hotkeys.bindings, learned: false, learning: hotkeys.learning != nil)
    }

    public func handleProgramChange(channel: Int, program: Int) throws {
        if triggers.learning != nil {
            _ = triggers.commands(forProgramChange: channel, program: program, page: currentPage)
            return
        }
        var handled = false
        for binding in triggers.midi where binding.action == .page && !binding.programChange && binding.channel == channel && binding.note == program {
            if let page = binding.livePage {
                try setPage(page)
                handled = true
            }
        }
        for command in triggers.commands(forProgramChange: channel, program: program, page: currentPage) {
            try perform(command)
            handled = true
        }
        if !handled, show.settings.liveTriggerScheme, channel == 16,
           let action = LiveTriggerMIDI.decode([0xCF, UInt8(clamping: program)]) {
            for command in liveTriggerCommands(action) { try perform(command) }
        }
    }

    /// Lightkey Live Triggers: notes pick the n-th button of the current page. Single-cue
    /// buttons behave as Flash, cue lists Activate. Program Change n selects the n-th page.
    /// CC1 transport is Ableton's and has nothing to run here.
    private func liveTriggerCommands(_ action: LiveTriggerAction) -> [TriggerCommand] {
        switch action {
        case .cueOn(let note), .cueOff(let note):
            var on = false
            if case .cueOn = action { on = true }
            guard let pageID = currentPage ?? show.pages.first?.id,
                  let page = show.pages.first(where: { $0.id == pageID }),
                  page.playbackIDs.indices.contains(note),
                  let playback = index.playbacks[page.playbackIDs[note]] else { return [] }
            if playback.cueIDs.count > 1 { return on ? [.go(playback.id)] : [] }
            return [.flash(playback.id, on)]
        case .page(let program):
            guard show.pages.indices.contains(program) else { return [] }
            return [.page(show.pages[program].id)]
        case .transport:
            return []
        }
    }

    /// MIDI Show Control over SysEx. GO/STOP/ALL_OFF map onto cue lists; a list number picks the
    /// playback by id or 1-based position, and no list means the first playback.
    @discardableResult
    public func handleSysEx(_ bytes: [UInt8]) throws -> [TriggerCommand] {
        guard let message = MSCParser.parse(bytes) else { return [] }
        let route = MSCRouter.route(message, myDeviceID: UInt8(clamping: show.settings.mscDeviceID))
        let commands = mscCommands(route)
        for command in commands { try perform(command) }
        return commands
    }

    private func mscPlayback(_ list: String?) -> String? {
        guard let list else { return show.playbacks.first?.id }
        if index.playbacks[list] != nil { return list }
        if let number = Int(list), show.playbacks.indices.contains(number - 1) { return show.playbacks[number - 1].id }
        return nil
    }

    private func mscCommands(_ route: MSCRoute) -> [TriggerCommand] {
        let running = show.playbacks.map(\.id).filter { runtimes[$0]?.active == true }
        switch route {
        case .go(let cue, let list):
            guard let id = mscPlayback(list) else { return [] }
            if let cue, let number = Double(cue), number >= 1 { return [.gotoCue(playback: id, number: Int(number))] }
            return [.go(id)]
        case .stop(let list):
            guard let list else { return running.map(TriggerCommand.release) }
            guard let id = mscPlayback(list) else { return [] }
            return [.release(id)]
        case .allOff:
            return running.map(TriggerCommand.release)
        case .resume, .ignore:
            return []
        }
    }

    /// Lightkey frame ◀ ▶: the next or previous button of a frame in reading order, wrapping.
    public func stepFrame(_ title: String, forward: Bool) throws {
        let members = tiles(on: currentPage).filter { $0.frame == title }
        let order = FrameStep.order(ids: members.map(\.id), rects: members.map { [$0.x, $0.y] })
        let current = order.first { id in
            guard let tile = members.first(where: { $0.id == id }), let runtime = runtimes[tile.playbackID] else { return false }
            return runtime.active && !runtime.releasing
        }
        guard let next = FrameStep.next(current: current, order: order, forward: forward),
              let tile = members.first(where: { $0.id == next }) else { return }
        try press(tile.playbackID, down: true)
    }

    /// Lightkey frame action "Deactivate all cues in this frame".
    public func deactivateFrame(_ title: String) throws {
        let members = tiles(on: currentPage).filter { $0.frame == title }
        var frameOf: [String: String] = [:]
        for tile in members { frameOf[tile.playbackID] = title }
        let active = Set(members.map(\.playbackID).filter { runtimes[$0]?.active == true && runtimes[$0]?.releasing != true })
        for id in FrameActions.activeIn(frame: title, frameOf: frameOf, active: active) { try release(id) }
    }

    @discardableResult
    public func handleCompanion(button: String, down: Bool) throws -> HotkeyEventResult {
        if hotkeys.capture(.companion(button), down: down) {
            return HotkeyEventResult(commands: [], bindings: hotkeys.bindings, learned: true, learning: false)
        }
        let commands = hotkeys.commands(matching: .companion(button), down: down, value: nil)
        for command in commands { try perform(command) }
        return HotkeyEventResult(commands: commands, bindings: hotkeys.bindings, learned: false, learning: hotkeys.learning != nil)
    }

    public func clearControls(_ request: HotkeyLearn) -> [HotkeyBinding] {
        hotkeys.clear(matching: request)
        return hotkeys.bindings
    }

    public func learnMIDI(_ request: MIDILearn) {
        triggers.learn(request)
    }

    @discardableResult
    public func handleOSC(_ data: Data) throws -> HotkeyEventResult {
        var commands: [TriggerCommand] = []
        var learned = false
        for message in OSC.decode(data) {
            let address = message.address
            let down = oscIsDown(message)
            if hotkeys.learning != nil {
                let source: ControlSource
                if let button = companionButton(address) {
                    source = .companion(button)
                } else {
                    source = .osc(address)
                }
                if hotkeys.capture(source, down: true) { learned = true }
                continue
            }
            if let button = companionButton(address) {
                let matched = hotkeys.commands(matching: .companion(button), down: down, value: nil)
                commands.append(contentsOf: matched)
                for command in matched { try perform(command) }
                continue
            }
            let matched = hotkeys.commands(matching: .osc(address), down: down, value: nil)
            commands.append(contentsOf: matched)
            for command in matched { try perform(command) }
            for command in triggers.commands(for: message, addresses: show.settings.oscTriggers) {
                try perform(command)
                commands.append(command)
            }
        }
        return HotkeyEventResult(commands: commands, bindings: hotkeys.bindings, learned: learned, learning: hotkeys.learning != nil)
    }

    private func companionButton(_ address: String) -> String? {
        for prefix in ["/companion/", "/streamdeck/"] where address.hasPrefix(prefix) {
            let button = String(address.dropFirst(prefix.count))
            return button.isEmpty ? address : button
        }
        return nil
    }

    private func oscIsDown(_ message: OSCMessage) -> Bool {
        switch message.arguments.first {
        case .bool(let value): return value
        case .int(let value): return value != 0
        case .float(let value): return value >= 0.5
        default: return true
        }
    }

    public func feedbackOSC() -> [Data] {
        guard let snapshot = stream.latest else { return [] }
        return Feedback.messages(for: snapshot).map(OSC.encode)
    }

    public func midiFeedbackChanges(channel: Int, firstNote: Int, firstController: Int) -> [[UInt8]] {
        // Build current state
        var current: [String: Double] = [:]
        
        // Process page feedback messages
        for m in midiPageFeedback(channel: channel, firstNote: firstNote) {
            current["n\(m[1])"] = m[2] > 0 ? 1 : 0
        }
        
        // Process fader feedback messages
        for m in midiFaderFeedback(channel: channel, firstController: firstController) {
            current["c\(m[1])"] = Double(m[2]) / 127
        }
        
        // Get changes
        let changes = FeedbackDiff.changes(previous: midiFeedbackSent, current: current, epsilon: 0.001)
        midiFeedbackSent = current
        
        // Emit messages for each change
        var emitted: [[UInt8]] = []
        for change in changes {
            guard let number = Int(change.address.dropFirst()) else { continue }
            
            if change.address.starts(with: "n") {
                // Note message
                emitted.append(MIDIFeedback.note(channel: channel, note: number, on: change.value > 0.5))
            } else {
                // CC message
                emitted.append(MIDIFeedback.cc(channel: channel, controller: number, value: change.value))
            }
        }
        
        return emitted
    }

    public func resetMIDIFeedback() {
        midiFeedbackSent = [:]
        midiButtonSent = [:]
    }

    /// Note on/off for learned button bindings whose on-state changed since the last call.
    public func midiButtonFeedback() -> [[UInt8]] {
        var current: [String: (channel: Int, note: Int, on: Bool)] = [:]
        for binding in triggers.midi {
            guard binding.controller == nil, !binding.programChange else { continue }
            switch binding.action {
            case .go, .toggle, .flash, .temp, .cue, .back, .release:
                break
            case .blackout, .page:
                continue
            }
            let on = buttonBindingIsOn(binding)
            let key = "\(binding.channel):\(binding.note)"
            if let existing = current[key] {
                current[key] = (existing.channel, existing.note, existing.on || on)
            } else {
                current[key] = (binding.channel, binding.note, on)
            }
        }
        var emitted: [[UInt8]] = []
        for key in current.keys.sorted() {
            guard let item = current[key], midiButtonSent[key] != item.on else { continue }
            emitted.append(MIDIFeedback.note(channel: item.channel, note: item.note, on: item.on))
        }
        for key in midiButtonSent.keys where current[key] == nil {
            let parts = key.split(separator: ":")
            guard parts.count == 2, let channel = Int(parts[0]), let note = Int(parts[1]) else { continue }
            emitted.append(MIDIFeedback.note(channel: channel, note: note, on: false))
        }
        midiButtonSent = current.mapValues(\.on)
        return emitted
    }

    private func buttonBindingIsOn(_ binding: MIDIBinding) -> Bool {
        if let id = binding.playbackID, let runtime = runtimes[id] {
            return runtime.active && !runtime.releasing
        }
        if let name = binding.cueName, !name.isEmpty {
            for playback in show.playbacks {
                guard let runtime = runtimes[playback.id], runtime.active, !runtime.releasing,
                      let index = runtime.cueIndex, playback.cueIDs.indices.contains(index) else { continue }
                let cueID = playback.cueIDs[index]
                if cueID == name || self.index.cues[cueID]?.name == name { return true }
            }
        }
        return false
    }

    private func effectSampleTime() -> Double {
        tempo.advance(to: time)
        return TempoSync.effectTime(
            wall: time,
            beat: tempo.activeBeat,
            referenceBPM: tempoReferenceBPM,
            synced: syncTempo,
            running: tempo.activeRunning
        )
    }

    // MARK: Readback

    public func value(fixture: String, attribute: String) -> Double? {
        guard hasRendered else { return nil }
        return finalLevels[FixtureAttribute(fixture: fixture, attribute: attribute)]
    }

    /// Playback id that won this attribute, `programmerOwnerID`, `parkOwnerID`, or nil for the fixture default.
    public func controllingPlayback(fixture: String, attribute: String) -> String? {
        guard hasRendered else { return nil }
        return lastOwners[FixtureAttribute(fixture: fixture, attribute: attribute)]
    }

    public func dmx(universe: Int, address: Int) -> Int {
        guard address >= 1, address <= 512, let slots = universes[universe], address - 1 < slots.count else {
            return 0
        }
        return Int(slots[address - 1])
    }

    public func stageReport() -> String {
        var lines: [String] = []
        lines.append("\(show.name)  master \(format(grandMaster))  blackout \(blackout ? "ON" : "off")")
        for playback in show.playbacks {
            guard let runtime = runtimes[playback.id] else { continue }
            let cueName = cueName(playback, runtime) ?? "-"
            let state = !runtime.active ? "off" : (runtime.releasing ? "out" : "ON ")
            lines.append("\(state) \(playback.id)  cue \(cueName)  fader \(format(runtime.fader))  priority \(playback.priority)")
        }
        for universe in universes.keys.sorted() {
            let slots = universes[universe] ?? []
            let live = slots.enumerated().compactMap { index, level -> String? in
                level == 0 ? nil : "\(index + 1):\(level)"
            }
            lines.append("Universe \(universe): \(live.isEmpty ? "(dark)" : live.joined(separator: " "))")
        }
        return lines.joined(separator: "\n")
    }

    // MARK: Rendering

    private func render() {
        updateReleases()
        let merged = self.merged()
        lastPreSafety = merged.values
        lastOwners = merged.owners
        for key in parked.keys {
            lastOwners[key] = Self.parkOwnerID
        }
        var levels = merged.values
        applyEffects(&levels)
        applyCueEffects(&levels)
        applySpatialPreview(&levels)
        for values in livePresets.values {
            for (key, value) in values where parked[key] == nil {
                levels[key] = value
                lastOwners[key] = "@live"
            }
        }
        if programmerEnabled && !blind {
            for (key, value) in programmerValues where parked[key] == nil {
                levels[key] = value
                lastOwners[key] = Self.programmerOwnerID
            }
        }
        applyProgrammerEffects(&levels)
        for (key, value) in parked {
            levels[key] = value
        }
        applyDesk(&levels)
        // The effect pad sits above playbacks and under park. Snapshot parked
        // attributes after desk scaling, merge the pad, then put the park back
        // so a parked channel cannot be painted over. The grand master and
        // blackout still run below.
        if padLayer.enabled {
            var heldPark: [FixtureAttribute: Double] = [:]
            heldPark.reserveCapacity(parked.count)
            for key in parked.keys {
                if let value = levels[key] {
                    heldPark[key] = value
                }
            }
            padLayer.apply(to: &levels)
            for (key, value) in heldPark {
                levels[key] = value
            }
        }
        if blackout || grandMaster != 1 {
            for key in levels.keys where index.isIntensity(key) {
                if grandMaster != 1, ignoresMaster(key) { continue }
                var value = (levels[key] ?? 0) * grandMaster
                if blackout { value = 0 }
                levels[key] = value
            }
        }
        applyIdentify(&levels)
        finalLevels = levels
        lastFinal = levels
        if freeze, hasRendered {
            output.send(universes: universes, at: time)
            publishRendered(universes: universes)
            stream.publish(makeSnapshot())
            return
        }
        let buffers = renderBuffers(levels)
        universes = buffers
        hasRendered = true
        output.send(universes: buffers, at: time)
        publishRendered(universes: buffers)
        let snapshot = makeSnapshot()
        stream.publish(snapshot)
    }

    private func publishRendered(universes: [Int: [UInt8]]) {
        rendered = RenderedFrame.capture(
            show: show,
            time: time,
            grandMaster: grandMaster,
            blackout: blackout,
            levels: finalLevels,
            owners: lastOwners,
            universes: universes
        )
    }

    private func renderBuffers(_ levels: [FixtureAttribute: Double]) -> [Int: [UInt8]] {
        var buffers: [Int: [UInt8]] = [:]
        for universe in index.universes {
            buffers[universe] = Array(repeating: 0, count: 512)
        }
        for slot in index.slots.values {
            guard var buffer = buffers[slot.universe] else { continue }
            if disabled(slot.key.fixture) {
                DMXEncode.write(value: 0, resolution: slot.resolution, into: &buffer, address: slot.address)
                buffers[slot.universe] = buffer
                continue
            }
            var value = levels[slot.key] ?? slot.defaultValue
            if slot.invert { value = 1 - value }
            DMXEncode.write(value: value, resolution: slot.resolution, into: &buffer, address: slot.address)
            buffers[slot.universe] = buffer
        }
        return buffers
    }

    private func fixture(_ id: String) -> Fixture? {
        show.fixtures.first { $0.id == id }
    }

    private func disabled(_ id: String) -> Bool {
        fixture(id)?.disabled == true
    }

    private func ignoresMaster(_ key: FixtureAttribute) -> Bool {
        fixture(key.fixture)?.ignoreGrandMaster == true
    }

    private func applyDesk(_ levels: inout [FixtureAttribute: Double]) {
        let groups = Dictionary(uniqueKeysWithValues: show.groups.map { ($0.id, $0) })
        for group in show.groups {
            let scale = groupMasterLive[group.id] ?? group.master
            guard scale < 0.999 else { continue }
            let members = Set(GroupMath.orderedMembers(group, groups: groups))
            for key in Array(levels.keys) where index.isIntensity(key) && members.contains(key.fixture) && lastOwners[key] != Self.programmerOwnerID {
                levels[key] = (levels[key] ?? 0) * scale
            }
        }
        for page in show.pages where page.id == currentPage || page.frames.contains(where: \.pinned) {
            for item in page.frames where item.kind != "frame" && item.kind != "label" {
                let scale = frameLevelLive[item.id] ?? item.level
                guard scale < 0.999, let playbackID = item.playbackID else { continue }
                for key in Array(levels.keys) where index.isIntensity(key) && lastOwners[key] == playbackID {
                    levels[key] = (levels[key] ?? 0) * scale
                }
            }
            for box in page.frames where box.kind == "frame" {
                let scale = frameLevelLive[box.id] ?? box.level
                guard scale < 0.999 else { continue }
                let playbacks = Set(page.frames.filter { $0.section == box.title }.compactMap(\.playbackID))
                for key in Array(levels.keys) where index.isIntensity(key) && playbacks.contains(lastOwners[key] ?? "") {
                    levels[key] = (levels[key] ?? 0) * scale
                }
            }
        }
        for (playbackID, modifier) in cueModifiers {
            guard runtimes[playbackID]?.active == true, runtimes[playbackID]?.releasing != true else { continue }
            for key in Array(levels.keys) where lastOwners[key] == playbackID {
                levels[key] = ConsoleParity.apply(modifier, attribute: key.attribute, value: levels[key] ?? 0)
            }
            if modifier.hueShift != 0 {
                var fixtures: Set<String> = []
                for key in levels.keys where lastOwners[key] == playbackID && ["red", "green", "blue"].contains(key.attribute) {
                    fixtures.insert(key.fixture)
                }
                for fixture in fixtures {
                    let red = levels[FixtureAttribute(fixture: fixture, attribute: "red")] ?? 0
                    let green = levels[FixtureAttribute(fixture: fixture, attribute: "green")] ?? 0
                    let blue = levels[FixtureAttribute(fixture: fixture, attribute: "blue")] ?? 0
                    levels[FixtureAttribute(fixture: fixture, attribute: "red")] = ConsoleParity.shiftHue(red: red, green: green, blue: blue, turns: modifier.hueShift, channel: "red")
                    levels[FixtureAttribute(fixture: fixture, attribute: "green")] = ConsoleParity.shiftHue(red: red, green: green, blue: blue, turns: modifier.hueShift, channel: "green")
                    levels[FixtureAttribute(fixture: fixture, attribute: "blue")] = ConsoleParity.shiftHue(red: red, green: green, blue: blue, turns: modifier.hueShift, channel: "blue")
                }
            }
        }
        if !soloFixtures.isEmpty {
            for key in Array(levels.keys) where index.isIntensity(key) && !soloFixtures.contains(key.fixture) {
                levels[key] = 0
            }
        }
    }

    private func applyIdentify(_ levels: inout [FixtureAttribute: Double]) {
        for id in identifyFixtures where !disabled(id) {
            let key = FixtureAttribute(fixture: id, attribute: "dimmer")
            if index.slots[key] != nil { levels[key] = 1 }
        }
    }

    private func advanceHolds() {
        for playback in show.playbacks {
            guard let runtime = runtimes[playback.id], let until = runtime.holdUntil, time >= until else { continue }
            runtime.holdUntil = nil
            try? go(playback.id)
        }
    }

    public func stopSequence(_ id: String) {
        sequencePlayers.removeValue(forKey: id)
        render()
    }

    private func advanceSequences() {
        for sequence in show.sequences {
            guard var player = sequencePlayers[sequence.id] else { continue }
            
            // Handle fade logic for sequences with .seconds timing and at least one step with fade > 0
            if sequence.timing == .seconds && sequence.steps.contains(where: { $0.fade > 0 }) {
                let pos = SequenceMath.position(of: sequence, elapsed: time - player.startedAt)
                let to = presetValues(sequence.steps[pos.step].presetID)
                let values = pos.previous.map { 
                    SequenceMath.blend(from: presetValues(sequence.steps[$0].presetID), to: to, mix: pos.mix, isFadeable: { index.isFadeable($0) }) 
                } ?? to
                for (key, value) in values {
                    programmerValues[key] = value
                }
                programmerEnabled = true
                
                if pos.finished {
                    sequencePlayers.removeValue(forKey: sequence.id)
                } else {
                    sequencePlayers[sequence.id] = player
                }
                continue
            }
            
            if let preset = player.due(sequence: sequence, now: time, bpm: tapBPM) {
                try? recallPreset(preset)
                log("Sequence \(sequence.id) \(preset)")
            }
            sequencePlayers[sequence.id] = player
        }
    }

    private func effects(for cue: Cue) -> [CueEffect] {
        var list: [CueEffect] = []
        for presetID in cue.presets {
            if let preset = index.presets[presetID] {
                list.append(contentsOf: preset.effects)
            }
        }
        list.append(contentsOf: cue.effects)
        return list
    }
    
    private func shouldContinueEffect(_ currentEffect: CueEffect, from previousEffects: [CueEffect]) -> Bool {
        // Look for an effect with the same ID and matching modifiers
        guard let previousEffect = previousEffects.first(where: { $0.id == currentEffect.id }) else {
            return false
        }
        
        // Check if all modifier values are equal
        return 
            currentEffect.speedHz == previousEffect.speedHz &&
            currentEffect.bpm == previousEffect.bpm &&
            currentEffect.size == previousEffect.size &&
            currentEffect.fan == previousEffect.fan &&
            currentEffect.direction == previousEffect.direction &&
            currentEffect.wings == previousEffect.wings &&
            currentEffect.blocks == previousEffect.blocks &&
            currentEffect.grouping == previousEffect.grouping &&
            currentEffect.angle == previousEffect.angle &&
            currentEffect.elevation == previousEffect.elevation &&
            currentEffect.width == previousEffect.width &&
            currentEffect.spatialTarget == previousEffect.spatialTarget &&
            currentEffect.imageColumns == previousEffect.imageColumns &&
            currentEffect.fixtureIDs == previousEffect.fixtureIDs &&
            currentEffect.groupIDs == previousEffect.groupIDs &&
            currentEffect.colors == previousEffect.colors &&
            currentEffect.beamIDs == previousEffect.beamIDs
    }

    private func applyCueEffects(_ levels: inout [FixtureAttribute: Double]) {
        var modes: [String: FixtureMode] = [:]
        for fixture in show.fixtures {
            if let type = index.types[fixture.typeID], let mode = type.modes.first(where: { $0.id == fixture.modeID }) {
                modes[fixture.id] = mode
            }
        }
        let room = show.scene?.room ?? .default
        let ordered = show.playbacks.sorted { $0.priority < $1.priority }
        for playback in ordered {
            guard let runtime = runtimes[playback.id], runtime.active, !runtime.releasing else { continue }
            for effect in runtime.storedEffects {
                let sampled = EffectSampler.values(
                    effect,
                    fixtures: show.fixtures,
                    modes: modes,
                    groups: show.groups,
                    room: room,
                    time: effectSampleTime()
                )
                for (key, value) in sampled where parked[key] == nil {
                    if let owner = lastOwners[key], priority(of: owner) > playback.priority { continue }
                    levels[key] = value
                    lastOwners[key] = playback.id
                }
            }
        }
    }

    private func applySpatialPreview(_ levels: inout [FixtureAttribute: Double]) {
        guard let effect = spatialPreview, effect.kind.usesVenue else { return }
        var modes: [String: FixtureMode] = [:]
        for fixture in show.fixtures {
            if let type = index.types[fixture.typeID], let mode = type.modes.first(where: { $0.id == fixture.modeID }) {
                modes[fixture.id] = mode
            }
        }
        let room = show.scene?.room ?? .default
        let sampled = EffectSampler.values(effect, fixtures: show.fixtures, modes: modes, groups: show.groups, room: room, time: effectSampleTime())
        for (key, value) in sampled where parked[key] == nil && index.slots[key] != nil {
            levels[key] = value
            lastOwners[key] = Self.previewOwnerID
        }
    }

    private func priority(of owner: String) -> Int {
        if owner == Self.programmerOwnerID { return programmerPriority }
        if owner == Self.parkOwnerID { return Int.max }
        return show.playbacks.first { $0.id == owner }?.priority ?? 0
    }

    private func applyEffects(_ levels: inout [FixtureAttribute: Double]) {
        for effect in effects {
            let offset = effect.sample(at: effectSampleTime()) * effect.size
            guard offset != 0 else { continue }
            for key in effect.attributes where parked[key] == nil {
                let base = levels[key] ?? index.defaults[key] ?? 0
                levels[key] = clamp01(base + offset)
            }
        }
    }

    /// Effects run before the programmer, so a value held in the programmer would hide them. Add the effect offset on top of held values too.
    private func applyProgrammerEffects(_ levels: inout [FixtureAttribute: Double]) {
        guard programmerEnabled && !blind else { return }
        for effect in effects {
            let offset = effect.sample(at: effectSampleTime()) * effect.size
            guard offset != 0 else { continue }
            for key in effect.attributes where parked[key] == nil {
                guard let held = programmerValues[key] else { continue }
                levels[key] = clamp01(held + offset)
            }
        }
    }

    private func updateReleases() {
        for playback in show.playbacks {
            guard let runtime = runtimes[playback.id], runtime.releasing else { continue }
            let progress = runtime.releaseDuration <= 0
                ? 1
                : (time - runtime.releaseStart) / runtime.releaseDuration
            if progress >= 1 {
                runtime.releasing = false
                runtime.active = false
                runtime.frozen = nil
                runtime.programs = [:]
                runtime.releaseProgress = 1
            } else {
                runtime.releaseProgress = max(0, progress)
            }
        }
    }

    private func merged(excluding: String? = nil) -> MergeResult {
        Merger.merge(
            defaults: index.defaults,
            inputs: mergeInputs(excluding: excluding),
            isIntensity: { self.index.isIntensity($0) }
        )
    }

    private func mergeInputs(excluding: String?) -> [MergeInput] {
        var inputs: [MergeInput] = []
        for playback in show.playbacks where playback.id != excluding {
            guard let runtime = runtimes[playback.id], runtime.active else { continue }
            let values: [FixtureAttribute: MergeValue]
            if runtime.releasing, let frozen = runtime.frozen {
                values = frozen.mapValues { MergeValue(value: $0, releaseProgress: runtime.releaseProgress) }
            } else {
                values = programContribution(playback, runtime)
            }
            inputs.append(MergeInput(
                id: playback.id,
                priority: playback.priority,
                serial: runtime.serial,
                dimmerHTP: playback.dimmerHTP,
                values: values
            ))
        }
        if programmerEnabled && !blind && excluding != Self.programmerOwnerID {
            let values = programmerValues.mapValues { MergeValue(value: $0, releaseProgress: 0) }
            inputs.append(MergeInput(
                id: Self.programmerOwnerID,
                priority: programmerPriority,
                serial: Int.max,
                dimmerHTP: false,
                values: values
            ))
        }
        return inputs
    }

    private func programContribution(_ playback: Playback, _ runtime: PlaybackRuntime) -> [FixtureAttribute: MergeValue] {
        var result: [FixtureAttribute: MergeValue] = [:]
        if playback.faderMode == .manual {
            let fader = runtime.flashHeld ? 1 : clamp01(runtime.fader)
            for (key, program) in runtime.programs {
                let target = program.to ?? program.from
                if program.releasing {
                    let progress = program.snap || !index.isFadeable(key) ? (fader >= 0.5 ? 1 : 0) : fader
                    if progress < 1 {
                        result[key] = MergeValue(value: program.from, releaseProgress: progress)
                    }
                    continue
                }
                let value: Double
                if program.snap || !index.isFadeable(key) {
                    value = fader >= 0.5 ? target : program.from
                } else {
                    value = program.from + (target - program.from) * fader
                }
                result[key] = MergeValue(value: value, releaseProgress: 0)
            }
            return result
        }

        let elapsed = time - runtime.cueStartedAt
        for (key, program) in runtime.programs {
            let evaluated = program.evaluate(elapsed: elapsed)
            if evaluated.releaseProgress >= 1 { continue }
            result[key] = MergeValue(value: evaluated.value, releaseProgress: evaluated.releaseProgress)
        }
        let scale = runtime.flashHeld ? 1 : clamp01(runtime.fader)
        if scale < 0.5 {
            // Lightkey: on a fader, properties that cannot fade (gobo slots, wheel steps) switch at 50%.
            for key in Array(result.keys) where !index.isIntensity(key) && !index.isFadeable(key) {
                result.removeValue(forKey: key)
            }
        }
        if scale != 1 {
            for key in Array(result.keys) where index.isIntensity(key) {
                guard var entry = result[key] else { continue }
                entry.value *= scale
                result[key] = entry
            }
        }
        return result
    }

    // MARK: Cue changes

    private func beginCue(
        _ playback: Playback,
        index cueIndex: Int,
        instant: Bool = false,
        chain: Set<LinkVisit> = [],
        links: Bool = true
    ) throws {
        guard let runtime = runtimes[playback.id] else { return }
        guard playback.cueIDs.indices.contains(cueIndex) else {
            throw LightError("Playback \(playback.id) has no cue \(cueIndex + 1)")
        }
        let cueID = playback.cueIDs[cueIndex]
        let cueKey = LinkVisit.cue(playback: playback.id, cue: cueID)
        if links && (chain.contains(cueKey) || chain.count > 64) { return }
        var chain = chain
        if links { chain.insert(cueKey) }

        if let group = playback.exclusiveGroup {
            for other in show.playbacks where other.id != playback.id && other.exclusiveGroup == group {
                beginRelease(other.id, chain: chain, links: links)
            }
        }
        if hasRendered {
            render()
        }
        let previous = assertedKeys(playback, runtime)
        let others = claims(except: playback.id)
        let fromLevels = fromLevels(for: playback, runtime: runtime)
        let previousCueID: String? = runtime.cueIndex.flatMap { index in
            playback.cueIDs.indices.contains(index) ? playback.cueIDs[index] : nil
        }
        let becomingActive = !(runtime.active && !runtime.releasing)
        if becomingActive {
            nextSerial += 1
            runtime.serial = nextSerial
        }
        runtime.releasing = false
        runtime.frozen = nil
        runtime.releaseProgress = 0
        runtime.active = true

        let cues = try playback.cueIDs.map { id -> Cue in
            guard let cue = index.cues[id] else {
                throw LightError("Playback \(playback.id) references missing cue \(id)")
            }
            return cue
        }
        guard cues.indices.contains(cueIndex) else {
            throw LightError("Playback \(playback.id) has no cue \(cueIndex + 1)")
        }
        var programs = try CueCompiler.compile(
            playback: playback,
            cues: cues,
            cueIndex: cueIndex,
            index: index,
            previousKeys: previous,
            fromLevels: fromLevels,
            finalLevels: lastFinal,
            others: others,
            mySerial: runtime.serial
        )
        if instant {
            for key in programs.keys {
                programs[key]?.start = 0
                programs[key]?.duration = 0
                programs[key]?.bwm = nil
            }
        }
        runtime.programs = programs
        runtime.cueIndex = cueIndex
        runtime.cueStartedAt = time
        cueModifiers[playback.id] = cues[cueIndex].modifier
        if let hold = cues[cueIndex].hold {
            let scale = max(0.05, cues[cueIndex].modifier?.fadeScale ?? 1)
            runtime.holdUntil = time + hold * scale
        } else {
            runtime.holdUntil = nil
        }
        runtime.storedEffects = effects(for: cues[cueIndex])
        
        // Preserve effect phases when possible for continuity across cues
        if let previousCueID, let previousCue = index.cues[previousCueID] {
            let previousEffects = effects(for: previousCue)
            for (index, currentEffect) in runtime.storedEffects.enumerated() {
                if shouldContinueEffect(currentEffect, from: previousEffects) {
                    // Find the matching effect in previous cue and preserve its phase
                    if let previousMatchingEffect = previousEffects.first(where: { $0.id == currentEffect.id }) {
                        runtime.storedEffects[index].phase = previousMatchingEffect.phase
                    }
                }
            }
        }
        if links {
            if let previousCueID, previousCueID != cueID {
                fireCueLinks(previousCueID, when: .release, chain: chain)
            }
            if becomingActive {
                let playbackKey = LinkVisit.playback(playback.id)
                if !chain.contains(playbackKey) {
                    var playbackChain = chain
                    playbackChain.insert(playbackKey)
                    firePlaybackLinks(playback, when: .activate, chain: playbackChain)
                    chain = playbackChain
                }
            }
            fireCueLinks(cueID, when: .activate, chain: chain)
        }
        render()
    }

    private func beginRelease(_ id: String, duration: Double? = nil, chain: Set<LinkVisit> = [], links: Bool = true) {
        let playbackKey = LinkVisit.playback(id)
        if links && (chain.contains(playbackKey) || chain.count > 64) { return }
        var chain = chain
        if links { chain.insert(playbackKey) }
        guard let playback = index.playbacks[id], let runtime = runtimes[id], runtime.active else { return }
        let cueID: String? = runtime.cueIndex.flatMap { index in
            playback.cueIDs.indices.contains(index) ? playback.cueIDs[index] : nil
        }
        let values = contributedValues(playback, runtime)
        let cueFade: Double
        if let cueIndex = runtime.cueIndex,
           playback.cueIDs.indices.contains(cueIndex),
           let cue = index.cues[playback.cueIDs[cueIndex]] {
            cueFade = cue.fadeOut
        } else {
            cueFade = 0
        }
        runtime.programs = [:]
        runtime.storedEffects = []
        runtime.frozen = values
        runtime.releasing = true
        runtime.releaseStart = time
        runtime.releaseDuration = max(0, duration ?? playback.releaseTime ?? cueFade)
        runtime.releaseProgress = 0
        runtime.active = true
        if runtime.releaseDuration <= 0 {
            runtime.releasing = false
            runtime.active = false
            runtime.frozen = nil
            runtime.releaseProgress = 1
        }
        guard links else { return }
        if let cueID {
            let cueKey = LinkVisit.cue(playback: id, cue: cueID)
            if !chain.contains(cueKey) {
                var cueChain = chain
                cueChain.insert(cueKey)
                fireCueLinks(cueID, when: .release, chain: cueChain)
                chain = cueChain
            }
        }
        firePlaybackLinks(playback, when: .release, chain: chain)
    }

    private func go(_ id: String, chain: Set<LinkVisit>) throws {
        let playback = try requirePlayback(id)
        guard let next = goIndex(playback, runtimes[id]!) else { return }
        try beginCue(playback, index: next, chain: chain)
    }

    private func back(_ id: String, chain: Set<LinkVisit>) throws {
        let playback = try requirePlayback(id)
        let runtime = runtimes[id]!
        let destination = max(0, (runtime.cueIndex ?? 0) - (runtime.cueIndex == nil ? 0 : 1))
        guard playback.cueIDs.indices.contains(destination) else { return }
        try beginCue(playback, index: destination, chain: chain)
    }

    private func toggle(_ id: String, chain: Set<LinkVisit>, cueIndex: Int?) throws {
        let playback = try requirePlayback(id)
        let runtime = runtimes[id]!
        let onThis = runtime.active && !runtime.releasing && (cueIndex == nil || runtime.cueIndex == cueIndex)
        if onThis {
            beginRelease(id, chain: chain)
        } else if let cueIndex, playback.cueIDs.indices.contains(cueIndex) {
            try beginCue(playback, index: cueIndex, chain: chain)
        } else {
            try beginCue(playback, index: runtime.cueIndex ?? 0, chain: chain)
        }
    }

    private func contributedValues(_ playback: Playback, _ runtime: PlaybackRuntime) -> [FixtureAttribute: Double] {
        if runtime.releasing, let frozen = runtime.frozen {
            if runtime.releaseProgress <= 0 { return frozen }
            let under = merged(excluding: playback.id).values
            var blended: [FixtureAttribute: Double] = [:]
            for (key, value) in frozen {
                let below = under[key] ?? index.defaults[key] ?? 0
                blended[key] = value + (below - value) * runtime.releaseProgress
            }
            return blended
        }
        let contribution = programContribution(playback, runtime)
        let needsUnder = contribution.values.contains { $0.releaseProgress > 0 }
        let under = needsUnder ? merged(excluding: playback.id).values : [:]
        var values: [FixtureAttribute: Double] = [:]
        for (key, entry) in contribution {
            if entry.releaseProgress > 0 {
                let below = under[key] ?? index.defaults[key] ?? 0
                values[key] = entry.value + (below - entry.value) * entry.releaseProgress
            } else {
                values[key] = entry.value
            }
        }
        return values
    }

    private func fromLevels(for playback: Playback, runtime: PlaybackRuntime) -> [FixtureAttribute: Double] {
        let owned = unscaledLevels(playback, runtime)
        var levels: [FixtureAttribute: Double] = [:]
        for key in index.defaults.keys {
            if lastOwners[key] == playback.id, let value = owned[key] {
                levels[key] = value
            } else {
                levels[key] = lastPreSafety[key] ?? index.defaults[key] ?? 0
            }
        }
        return levels
    }

    private func unscaledLevels(_ playback: Playback, _ runtime: PlaybackRuntime) -> [FixtureAttribute: Double] {
        guard runtime.active, !runtime.releasing else { return [:] }
        if playback.faderMode == .manual { return [:] }
        let elapsed = time - runtime.cueStartedAt
        var levels: [FixtureAttribute: Double] = [:]
        for (key, program) in runtime.programs {
            let evaluated = program.evaluate(elapsed: elapsed)
            if evaluated.releaseProgress > 0 { continue }
            levels[key] = evaluated.value
        }
        return levels
    }

    private func assertedKeys(_ playback: Playback, _ runtime: PlaybackRuntime) -> Set<FixtureAttribute> {
        guard runtime.active else { return [] }
        if runtime.releasing, let frozen = runtime.frozen { return Set(frozen.keys) }
        return Set(programContribution(playback, runtime).keys)
    }

    private func claims(except id: String) -> [FixtureAttribute: OtherClaim] {
        var map: [FixtureAttribute: OtherClaim] = [:]
        func consider(_ key: FixtureAttribute, priority: Int, serial: Int) {
            if let existing = map[key] {
                let stronger = priority > existing.priority || (priority == existing.priority && serial > existing.serial)
                if stronger { map[key] = OtherClaim(priority: priority, serial: serial) }
            } else {
                map[key] = OtherClaim(priority: priority, serial: serial)
            }
        }
        for playback in show.playbacks where playback.id != id {
            guard let runtime = runtimes[playback.id] else { continue }
            for key in assertedKeys(playback, runtime) {
                consider(key, priority: playback.priority, serial: runtime.serial)
            }
        }
        if programmerEnabled {
            for key in programmerValues.keys {
                consider(key, priority: programmerPriority, serial: Int.max)
            }
        }
        for key in parked.keys {
            consider(key, priority: Int.max, serial: Int.max)
        }
        return map
    }

    private func goIndex(_ playback: Playback, _ runtime: PlaybackRuntime) -> Int? {
        let count = playback.cueIDs.count
        guard count > 0 else { return nil }
        guard let current = runtime.cueIndex else { return 0 }
        if current + 1 < count { return current + 1 }
        if playback.wrapAround || count == 1 { return 0 }
        if !runtime.active { return 0 }
        return nil
    }

    private func perform(_ command: TriggerCommand) throws {
        switch command {
        case .go(let id): try go(id)
        case .back(let id): try back(id)
        case .release(let id): try release(id)
        case .gotoCue(let id, let number): try goto(id, cue: number)
        case .fader(let id, let value): try setFader(id, value)
        case .flash(let id, let down): try flash(id, down: down)
        case .temp(let id, let down): try temp(id, down: down)
        case .toggle(let id): try toggle(id)
        case .blackout(let on): setBlackout(on)
        case .grandMaster(let value): setGrandMaster(value)
        case .page(let id): try setPage(id)
        case .cueNamed(let name): try goCue(named: name)
        case .swap(let id): try swap(id)
        case .selectGroup(let id): hotkeyGroupID = id
        case .effect(let id, let on): setEffectRunning(id, on)
        case .macro(let id): try runCueLinks(id)
        case .preset(let id): try recallPreset(id)
        case .buttonDown(let id): try ControlActions.fireButton(id, engine: self)
        case .buttonUp(let id): try ControlActions.releaseButton(id, engine: self)
        case .groupMaster(let id, let value): try ControlActions.setGroupMaster(id, value, engine: self)
        case .releaseCue(let name): try ControlActions.releaseCue(name, engine: self)
        }
    }

    private func requirePlayback(_ id: String) throws -> Playback {
        guard let playback = index.playbacks[id] else {
            throw LightError("Unknown playback \(id)")
        }
        return playback
    }

    private func makeSnapshot() -> EngineSnapshot {
        let playbacks = show.playbacks.map { playback -> PlaybackSnapshot in
            let runtime = runtimes[playback.id]!
            return PlaybackSnapshot(
                id: playback.id,
                name: playback.name,
                active: runtime.active,
                releasing: runtime.releasing,
                fader: runtime.fader,
                priority: playback.priority,
                cueNumber: runtime.cueIndex.map { $0 + 1 },
                cueID: runtime.cueIndex.flatMap { playback.cueIDs.indices.contains($0) ? playback.cueIDs[$0] : nil },
                cueName: cueName(playback, runtime),
                fadeProgress: fadeProgress(playback, runtime),
                exclusiveGroup: playback.exclusiveGroup
            )
        }
        return EngineSnapshot(
            time: time,
            grandMaster: grandMaster,
            blackout: blackout,
            page: currentPage,
            playbacks: playbacks
        )
    }

    private func cueName(_ playback: Playback, _ runtime: PlaybackRuntime) -> String? {
        guard let cueIndex = runtime.cueIndex, playback.cueIDs.indices.contains(cueIndex) else { return nil }
        return index.cues[playback.cueIDs[cueIndex]]?.name
    }

    private func fadeProgress(_ playback: Playback, _ runtime: PlaybackRuntime) -> Double {
        if runtime.releasing { return clamp01(runtime.releaseProgress) }
        if playback.faderMode == .manual { return clamp01(runtime.fader) }
        guard runtime.active else { return 0 }
        let elapsed = time - runtime.cueStartedAt
        let end = runtime.programs.values.map { $0.start + $0.duration }.max() ?? 0
        if end <= 0.000_001 { return 1 }
        return clamp01(elapsed / end)
    }

    private func format(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    // MARK: Links

    private func fireDueLinks() {
        guard !pendingLinks.isEmpty else { return }
        let due = pendingLinks.filter { $0.due <= time + 0.000_000_001 }.sorted { $0.due < $1.due }
        pendingLinks.removeAll { $0.due <= time + 0.000_000_001 }
        for item in due {
            performLink(item.action, chain: item.chain)
        }
    }

    private func fireCueLinks(_ cueID: String, when: LinkWhen, chain: Set<LinkVisit>) {
        guard let cue = index.cues[cueID] else { return }
        schedule(cue.links, when: when, chain: chain)
    }

    private func firePlaybackLinks(_ playback: Playback, when: LinkWhen, chain: Set<LinkVisit>) {
        schedule(playback.links, when: when, chain: chain)
    }

    private func schedule(_ links: [LinkedAction], when: LinkWhen, chain: Set<LinkVisit>) {
        guard chain.count <= 64 else { return }
        for action in links where action.when == when {
            if action.delay > 0.000_001 {
                pendingLinks.append(PendingLink(due: time + action.delay, action: action, chain: chain))
            } else {
                performLink(action, chain: chain)
            }
        }
    }

    private func performLink(_ action: LinkedAction, chain: Set<LinkVisit>) {
        guard let target = resolveLink(action) else { return }
        switch action.verb {
        case .activate:
            let index = target.cueIndex ?? (runtimes[target.playback.id]?.cueIndex ?? 0)
            guard target.playback.cueIDs.indices.contains(index) else { return }
            try? beginCue(target.playback, index: index, chain: chain)
        case .toggle:
            try? toggle(target.playback.id, chain: chain, cueIndex: target.cueIndex)
        case .release:
            beginRelease(target.playback.id, chain: chain)
        case .go:
            try? go(target.playback.id, chain: chain)
        case .back:
            try? back(target.playback.id, chain: chain)
        case .goto:
            let number = action.cueNumber ?? target.cueIndex.map { $0 + 1 }
            guard let number, number >= 1, number <= target.playback.cueIDs.count else { return }
            try? beginCue(target.playback, index: number - 1, chain: chain)
        case .fader:
            guard let level = action.level else { return }
            runtimes[target.playback.id]?.fader = clamp01(level)
        }
    }

    private func resolveLink(_ action: LinkedAction) -> (playback: Playback, cueIndex: Int?)? {
        if let cueID = action.cueID {
            if let playbackID = action.playbackID,
               let playback = index.playbacks[playbackID],
               let cueIndex = playback.cueIDs.firstIndex(of: cueID) {
                return (playback, cueIndex)
            }
            let owners = show.playbacks.filter { $0.cueIDs.contains(cueID) }
            guard owners.count == 1, let playback = owners.first, let cueIndex = playback.cueIDs.firstIndex(of: cueID) else {
                return nil
            }
            return (playback, cueIndex)
        }
        guard let playbackID = action.playbackID, let playback = index.playbacks[playbackID] else { return nil }
        return (playback, nil)
    }
}

private struct PendingLink {
    var due: Double
    var action: LinkedAction
    var chain: Set<LinkVisit>
}

private enum LinkVisit: Hashable {
    case cue(playback: String, cue: String)
    case playback(String)
}

final class PlaybackRuntime {
    var active = false
    var releasing = false
    var releaseProgress = 0.0
    var releaseStart = 0.0
    var releaseDuration = 0.0
    var serial = 0
    var fader = 1.0
    var flashHeld = false
    var tempHeld = false
    var wasActiveBeforeFlash = false
    var cueIndex: Int?
    var cueStartedAt = 0.0
    var holdUntil: Double?
    var programs: [FixtureAttribute: AttrProgram] = [:]
    var storedEffects: [CueEffect] = []
    var frozen: [FixtureAttribute: Double]?
}
