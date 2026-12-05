import Foundation

/// Which CoreMIDI source is allowed to drive the show. An empty selection or "any" accepts every source.
public enum MIDISourceGate {
    public static func allows(sourceID: String?, selected: String) -> Bool {
        let chosen = selected.trimmingCharacters(in: .whitespacesAndNewlines)
        if chosen.isEmpty || chosen.caseInsensitiveCompare("any") == .orderedSame { return true }
        guard let sourceID else { return false }
        let trimmed = sourceID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        return trimmed == chosen
    }
}

/// Turns a learned target and one incoming message into a show binding.
public enum MIDILearnMachine {
    public static func binding(
        for pending: MIDILearn,
        channel: Int,
        note: Int,
        controller: Int? = nil,
        programChange: Bool = false
    ) -> MIDIBinding {
        MIDIBinding(
            channel: channel,
            note: note,
            action: pending.action,
            playbackID: pending.playbackID,
            cueName: pending.cueName,
            velocityIsFader: pending.velocityIsFader,
            livePage: pending.livePage,
            controller: controller,
            programChange: programChange
        )
    }
}

public enum MIDIBindingText {
    public static func line(_ binding: MIDIBinding) -> String {
        let message: String
        if binding.programChange {
            message = "Program \(binding.note)"
        } else if let controller = binding.controller {
            message = binding.velocityIsFader ? "CC \(controller) fader" : "CC \(controller)"
        } else if binding.velocityIsFader {
            message = "Note \(binding.note) fader"
        } else {
            message = "Note \(binding.note)"
        }
        let target = binding.playbackID ?? binding.cueName ?? binding.livePage.map { "page \($0)" } ?? ""
        let page = binding.livePage.map { " · page \($0)" } ?? ""
        return "Ch \(binding.channel) · \(message) · \(binding.action.rawValue) · \(target)\(binding.playbackID == nil && binding.cueName == nil ? "" : page)"
    }
}

/// MIDI voices already parsed by `ConsoleParity.parseMIDI`, named for the trigger path.
public struct ShowMIDIEvent: Equatable {
    public enum Body: Equatable {
        case note(note: Int, velocity: Int, on: Bool)
        case control(controller: Int, value: Int)
        case program(Int)
        case pitch(Int)
        case clock
        case start
        case stop
    }

    public var channel: Int
    public var body: Body

    public init(channel: Int, body: Body) {
        self.channel = channel
        self.body = body
    }

    init(_ voice: MIDIVoice) {
        switch voice {
        case .note(let channel, let note, let velocity, let on):
            self.init(channel: channel, body: .note(note: note, velocity: velocity, on: on))
        case .control(let channel, let controller, let value):
            self.init(channel: channel, body: .control(controller: controller, value: value))
        case .program(let channel, let program):
            self.init(channel: channel, body: .program(program))
        case .pitch(let channel, let value):
            self.init(channel: channel, body: .pitch(value))
        case .clock:
            self.init(channel: 0, body: .clock)
        case .start:
            self.init(channel: 0, body: .start)
        case .stop:
            self.init(channel: 0, body: .stop)
        }
    }
}

public enum ShowMIDIParser {
    /// Parses a MIDI byte stream, including running status, using the existing voice parser.
    public static func events(_ bytes: [UInt8]) -> [ShowMIDIEvent] {
        ConsoleParity.parseMIDI(bytes).map(ShowMIDIEvent.init)
    }
}

/// OSC addresses for the six show triggers. `<name>` and `<id>` stand in for one path segment or several.
///
/// Defaults are the addresses `TriggerRouter` already accepts, so a show that never edits them keeps
/// `/light/cue/<name>/go`, `/light/playback/<id>/back`, `/light/button/<id>/fire`,
/// `/light/button/<id>/release`, `/light/playback/<id>/fader`, and `/light/blackout`.
public struct OSCTriggerAddresses: Codable, Equatable {
    public var cueGo: String
    public var cueBack: String
    public var buttonFire: String
    public var buttonRelease: String
    public var faderSet: String
    public var blackout: String

    public init(
        cueGo: String,
        cueBack: String,
        buttonFire: String,
        buttonRelease: String,
        faderSet: String,
        blackout: String
    ) {
        self.cueGo = cueGo
        self.cueBack = cueBack
        self.buttonFire = buttonFire
        self.buttonRelease = buttonRelease
        self.faderSet = faderSet
        self.blackout = blackout
    }

    public static let standard = OSCTriggerAddresses(
        cueGo: "/light/cue/<name>/go",
        cueBack: "/light/playback/<id>/back",
        buttonFire: "/light/button/<id>/fire",
        buttonRelease: "/light/button/<id>/release",
        faderSet: "/light/playback/<id>/fader",
        blackout: "/light/blackout"
    )

    /// Human-readable rows for the Triggers panel. The argument column is what the packet carries besides the address.
    public static let directory: [(role: String, address: String, arguments: String)] = [
        ("Cue go", standard.cueGo, "cue name replaces <name>"),
        ("Cue back", standard.cueBack, "playback id replaces <id>"),
        ("Button fire", standard.buttonFire, "button or playback id replaces <id>"),
        ("Button release", standard.buttonRelease, "button or playback id replaces <id>"),
        ("Fader set", standard.faderSet, "playback id replaces <id>; one number, 0...1"),
        ("Blackout", standard.blackout, "optional 0/1; missing means on"),
    ]
}

public enum OSCTriggerMap {
    public static func commands(for message: OSCMessage, addresses: OSCTriggerAddresses) -> [TriggerCommand] {
        var commands: [TriggerCommand] = []
        if let name = target(message, template: addresses.cueGo), !name.isEmpty {
            commands.append(.cueNamed(name))
        }
        if let id = target(message, template: addresses.cueBack), !id.isEmpty {
            commands.append(.back(id))
        }
        if let id = target(message, template: addresses.buttonFire), !id.isEmpty {
            commands.append(.buttonDown(id))
        }
        if let id = target(message, template: addresses.buttonRelease), !id.isEmpty {
            commands.append(.buttonUp(id))
        }
        if let id = target(message, template: addresses.faderSet), !id.isEmpty, let value = number(message) {
            commands.append(.fader(id, value))
        }
        if exact(message.address, addresses.blackout) {
            commands.append(.blackout(flag(message) ?? true))
        }
        return commands
    }

    /// Path capture for `<id>` / `<name>`, or the first string argument when the template has no token.
    static func target(_ message: OSCMessage, template: String) -> String? {
        let template = template.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !template.isEmpty else { return nil }
        if template.contains("<id>") || template.contains("<name>") {
            return capture(message.address, template: template)
        }
        guard message.address == template else { return nil }
        return string(message)
    }

    static func capture(_ address: String, template: String) -> String? {
        let token = template.contains("<name>") ? "<name>" : "<id>"
        guard let range = template.range(of: token) else { return nil }
        let prefix = String(template[..<range.lowerBound])
        let suffix = String(template[range.upperBound...])
        guard address.hasPrefix(prefix), address.hasSuffix(suffix) else { return nil }
        let start = address.index(address.startIndex, offsetBy: prefix.count)
        let end = address.index(address.endIndex, offsetBy: -suffix.count)
        guard start <= end else { return nil }
        let middle = String(address[start..<end])
        guard !middle.isEmpty, !middle.hasPrefix("/"), !middle.hasSuffix("/") else { return nil }
        return middle
    }

    private static func exact(_ address: String, _ template: String) -> Bool {
        let template = template.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !template.isEmpty, !template.contains("<") else { return false }
        return address == template
    }

    private static func number(_ message: OSCMessage) -> Double? {
        for argument in message.arguments {
            switch argument {
            case .float(let value): return value
            case .int(let value): return Double(value)
            case .string, .bool: continue
            }
        }
        return nil
    }

    private static func string(_ message: OSCMessage) -> String? {
        for argument in message.arguments {
            if case .string(let value) = argument {
                let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { return trimmed }
            }
        }
        return nil
    }

    private static func flag(_ message: OSCMessage) -> Bool? {
        switch message.arguments.first {
        case .bool(let value): return value
        case .int(let value): return value != 0
        case .float(let value): return value >= 0.5
        default: return nil
        }
    }
}

public protocol TempoSource {
    var bpm: Double { get }
    var beat: Double { get }
    var isRunning: Bool { get }
}

/// Tap tempo. Two taps 0.5s apart lock 120 BPM. The beat integral uses `BeatTime`.
public struct TapTempoSource: TempoSource {
    private var meter: TapTempo
    public private(set) var beat: Double = 0
    private var lastTime: Double?

    public init(bpm: Double = 120) {
        meter = TapTempo(bpm: bpm > 0 ? bpm : 120)
    }

    public var bpm: Double { meter.bpm }
    public var isRunning: Bool { true }

    public mutating func tap(at time: Double) -> Double {
        advance(to: time)
        return meter.tap(at: time)
    }

    public mutating func advance(to time: Double) {
        if let last = lastTime {
            if time + 0.000_000_1 < last {
                lastTime = time
                return
            }
            beat += BeatTime.beats(bpm: bpm, seconds: time - last)
        }
        lastTime = time
    }
}

/// MIDI timing clock. 24 pulses are one quarter note. BPM comes from the length of that quarter.
public struct MIDIClockSource: TempoSource {
    public static let pulsesPerQuarter = 24
    public private(set) var bpm: Double
    public private(set) var beat: Double = 0
    public private(set) var isRunning = false
    public private(set) var hasTempo = false
    private var pulsesInQuarter = 0
    private var quarterStart: Double?

    public init(bpm: Double = 120) {
        self.bpm = bpm > 0 ? bpm : 120
    }

    public mutating func start(at time: Double) {
        isRunning = true
        pulsesInQuarter = 0
        quarterStart = time
    }

    public mutating func stop() {
        isRunning = false
        pulsesInQuarter = 0
        quarterStart = nil
    }

    public mutating func pulse(at time: Double) {
        isRunning = true
        beat += 1.0 / Double(Self.pulsesPerQuarter)
        if quarterStart == nil { quarterStart = time }
        pulsesInQuarter += 1
        guard pulsesInQuarter >= Self.pulsesPerQuarter else { return }
        if let start = quarterStart, time - start > 0.05 {
            bpm = min(300, max(20, 60 / (time - start)))
            hasTempo = true
        }
        pulsesInQuarter = 0
        quarterStart = time
    }
}

/// Ableton Link is not vendored. The host can push a session tempo here until a real Link clock exists.
public struct LinkTempoSource: TempoSource {
    public static let sdkVendored = false
    public static let unavailableReason = "Ableton Link is stubbed. The Link SDK is not vendored; tap tempo and MIDI clock still drive the show."

    public var bpm: Double
    public var beat: Double
    public var isRunning: Bool

    public init(bpm: Double = 120, beat: Double = 0, isRunning: Bool = false) {
        self.bpm = bpm
        self.beat = beat
        self.isRunning = isRunning
    }

    public mutating func set(bpm: Double, beat: Double, running: Bool) {
        self.bpm = min(300, max(1, bpm))
        self.beat = max(0, beat)
        self.isRunning = running
    }
}

public struct TempoClock {
    public enum Kind: String, Codable, Equatable {
        case tap
        case midiClock
        case link
    }

    public var kind: Kind
    public var tap: TapTempoSource
    public var midiClock: MIDIClockSource
    public var link: LinkTempoSource

    public init(bpm: Double = 120, kind: Kind = .tap) {
        self.kind = kind
        self.tap = TapTempoSource(bpm: bpm)
        self.midiClock = MIDIClockSource(bpm: bpm)
        self.link = LinkTempoSource(bpm: bpm)
    }

    public mutating func advance(to time: Double) {
        if kind == .tap { tap.advance(to: time) }
    }

    public var bpm: Double {
        switch kind {
        case .tap: return tap.bpm
        case .midiClock: return midiClock.bpm
        case .link: return link.bpm
        }
    }

    public var activeBeat: Double {
        switch kind {
        case .tap: return tap.beat
        case .midiClock: return midiClock.beat
        case .link: return link.beat
        }
    }

    public var activeRunning: Bool {
        switch kind {
        case .tap: return tap.isRunning
        case .midiClock: return midiClock.isRunning && midiClock.hasTempo
        case .link: return link.isRunning
        }
    }
}

public enum TempoSync {
    /// Effect time. Wall time when sync is off. When sync is on, one beat lasts `60/referenceBPM` seconds of effect time, so a faster clock runs chases and effects faster without jumping the authored shape.
    public static func effectTime(wall: Double, beat: Double, referenceBPM: Double, synced: Bool, running: Bool) -> Double {
        guard synced, running, referenceBPM > 0 else { return wall }
        return BeatTime.seconds(bpm: referenceBPM, beats: beat)
    }

    public static func chaseSeconds(beats: Double, bpm: Double) -> Double {
        BeatTime.seconds(bpm: bpm, beats: beats)
    }
}
