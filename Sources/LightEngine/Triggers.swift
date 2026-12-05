import Foundation

public enum TriggerCommand: Equatable {
    case go(String)
    case back(String)
    case release(String)
    case gotoCue(playback: String, number: Int)
    case fader(String, Double)
    case flash(String, Bool)
    case temp(String, Bool)
    case toggle(String)
    case blackout(Bool)
    case grandMaster(Double)
    case page(Int)
    case cueNamed(String)
    /// Release every other running playback, then go this one.
    case swap(String)
    case selectGroup(String)
    /// Start or stop a stored effect by id.
    case effect(String, Bool)
    /// Run the linked actions stored on a cue.
    case macro(String)
    case preset(String)
    /// Press a live button down. Flash and temp hold; go and toggle fire.
    case buttonDown(String)
    /// Let a flash or temp button go, or release a go or toggle button.
    case buttonUp(String)
    /// Set a group master, 0...1.
    case groupMaster(String, Double)
    /// Release playbacks whose current cue is this id or name.
    case releaseCue(String)
}

public struct MIDIEvent: Equatable {
    public var channel: Int
    public var note: Int
    public var velocity: Int
    public var noteOn: Bool

    public init(channel: Int, note: Int, velocity: Int, noteOn: Bool) {
        self.channel = channel
        self.note = note
        self.velocity = velocity
        self.noteOn = noteOn
    }
}

public struct MIDILearn: Equatable {
    public var action: MIDIAction
    public var playbackID: String?
    public var cueName: String?
    public var velocityIsFader: Bool
    public var livePage: Int?

    public init(action: MIDIAction, playbackID: String? = nil, cueName: String? = nil, velocityIsFader: Bool = false, livePage: Int? = nil) {
        self.action = action
        self.playbackID = playbackID
        self.cueName = cueName
        self.velocityIsFader = velocityIsFader
        self.livePage = livePage
    }
}

/// Maps already-decoded MIDI notes and OSC messages onto engine commands.
///
/// Live MIDI ports are intentionally not opened here. CoreMIDI is Apple-only,
/// and the macOS app (or a network bridge) feeds notes in. Learn mode arms the
/// next note, control change, or program change and stores a binding without firing it.
public final class TriggerRouter {
    public private(set) var midi: [MIDIBinding]
    public private(set) var learning: MIDILearn?

    public init(midi: [MIDIBinding] = []) {
        self.midi = midi
    }

    public func learn(_ request: MIDILearn) {
        learning = request
    }

    public func cancelLearn() {
        learning = nil
    }

    /// Replaces the stored note map. Used when a show file is edited or reloaded.
    public func setMIDI(_ bindings: [MIDIBinding]) {
        midi = bindings
        learning = nil
    }

    public func commands(for event: MIDIEvent, page: Int? = nil) -> [TriggerCommand] {
        if event.noteOn, let pending = learning {
            midi.removeAll { $0.channel == event.channel && $0.note == event.note && $0.controller == nil && !$0.programChange }
            midi.append(MIDILearnMachine.binding(for: pending, channel: event.channel, note: event.note))
            learning = nil
            return []
        }
        let matches = midi.filter { binding in
            guard binding.controller == nil, !binding.programChange, binding.channel == event.channel, binding.note == event.note else { return false }
            if let livePage = binding.livePage, livePage != page { return false }
            return true
        }
        var commands: [TriggerCommand] = []
        for binding in matches {
            if event.noteOn && binding.velocityIsFader, let playback = binding.playbackID {
                commands.append(.fader(playback, clamp01(Double(event.velocity) / 127)))
            }
            if let command = command(for: binding, noteOn: event.noteOn) {
                commands.append(command)
            }
        }
        return commands
    }

    public func commands(for message: OSCMessage, addresses: OSCTriggerAddresses = .standard) -> [TriggerCommand] {
        var commands = builtinOSC(message)
        for extra in OSCTriggerMap.commands(for: message, addresses: addresses) where !commands.contains(extra) {
            commands.append(extra)
        }
        return commands
    }

    private func builtinOSC(_ message: OSCMessage) -> [TriggerCommand] {
        let parts = message.address.split(separator: "/").map(String.init)
        guard let root = parts.first else { return [] }
        if ["live", "palette", "output", "beat"].contains(root) { return lightkeyCommands(for: message) }
        guard root == "light" else { return [] }
        if parts.count >= 4, parts[1] == "cue", parts.last == "go" {
            let name = parts[2..<(parts.count - 1)].joined(separator: "/")
            return [.cueNamed(name)]
        }
        if parts.count >= 4, parts[1] == "cue", parts.last == "release" {
            let name = parts[2..<(parts.count - 1)].joined(separator: "/")
            return [.releaseCue(name)]
        }
        if parts.count >= 4, parts[1] == "button" {
            let verb = parts[parts.count - 1]
            let id = parts[2..<(parts.count - 1)].joined(separator: "/")
            switch verb {
            case "fire": return [.buttonDown(id)]
            case "release": return [.buttonUp(id)]
            default: return []
            }
        }
        if parts.count >= 4, parts[1] == "group", parts.last == "master", let value = numberArg(message) {
            let id = parts[2..<(parts.count - 1)].joined(separator: "/")
            return [.groupMaster(id, value)]
        }
        if parts.count == 2 && (parts[1] == "go" || parts[1] == "cue"), let name = stringArg(message) {
            return [.cueNamed(name)]
        }
        if parts.count == 2 && parts[1] == "blackout" {
            return [.blackout(boolArg(message) ?? true)]
        }
        if parts.count == 2 && parts[1] == "master", let value = numberArg(message) {
            return [.grandMaster(value)]
        }
        if parts.count == 2 && parts[1] == "page", let value = numberArg(message) {
            return [.page(Int(value))]
        }
        guard parts.count >= 4, parts[1] == "playback" else { return [] }
        let id = parts[2]
        switch parts[3] {
        case "go": return [.go(id)]
        case "back": return [.back(id)]
        case "release": return [.release(id)]
        case "toggle": return [.toggle(id)]
        case "goto":
            guard let number = numberArg(message) else { return [] }
            return [.gotoCue(playback: id, number: Int(number))]
        case "fader":
            guard let value = numberArg(message) else { return [] }
            return [.fader(id, value)]
        case "flash":
            return [.flash(id, boolArg(message) ?? true)]
        case "temp":
            return [.temp(id, boolArg(message) ?? true)]
        default:
            return []
        }
    }

    private func command(for binding: MIDIBinding, noteOn: Bool) -> TriggerCommand? {
        switch binding.action {
        case .go:
            return noteOn ? binding.playbackID.map(TriggerCommand.go) : nil
        case .back:
            return noteOn ? binding.playbackID.map(TriggerCommand.back) : nil
        case .release:
            return noteOn ? binding.playbackID.map(TriggerCommand.release) : nil
        case .toggle:
            return noteOn ? binding.playbackID.map(TriggerCommand.toggle) : nil
        case .flash:
            guard let id = binding.playbackID else { return nil }
            return .flash(id, noteOn)
        case .temp:
            guard let id = binding.playbackID else { return nil }
            return .temp(id, noteOn)
        case .blackout:
            return .blackout(noteOn)
        case .cue:
            guard noteOn, let name = binding.cueName else { return nil }
            return .cueNamed(name)
        case .page:
            guard noteOn, let page = binding.livePage else { return nil }
            return .page(page)
        }
    }

    public func commands(forControlChange channel: Int, controller: Int, value: Int, page: Int?) -> [TriggerCommand] {
        if let pending = learning {
            midi.removeAll { $0.channel == channel && $0.controller == controller }
            midi.append(MIDILearnMachine.binding(for: pending, channel: channel, note: 0, controller: controller))
            learning = nil
            return []
        }
        return midi.compactMap { binding in
            guard binding.channel == channel, binding.controller == controller else { return nil }
            if let wanted = binding.controllerValue, wanted != value { return nil }
            if let livePage = binding.livePage, livePage != page { return nil }
            if binding.velocityIsFader, binding.controllerValue == nil, let id = binding.playbackID {
                return .fader(id, clamp01(Double(value) / 127))
            }
            return command(for: binding, noteOn: value > 0)
        }
    }

    public func commands(forProgramChange channel: Int, program: Int, page: Int?) -> [TriggerCommand] {
        if let pending = learning {
            midi.removeAll { $0.programChange && $0.channel == channel && $0.note == program }
            var binding = MIDILearnMachine.binding(for: pending, channel: channel, note: program, programChange: true)
            if pending.action == .page, binding.livePage == nil {
                binding.livePage = program
            }
            midi.append(binding)
            learning = nil
            return []
        }
        return midi.compactMap { binding in
            guard binding.programChange, binding.channel == channel, binding.note == program else { return nil }
            if binding.action != .page, let livePage = binding.livePage, livePage != page { return nil }
            return command(for: binding, noteOn: true)
        }
    }

    private func numberArg(_ message: OSCMessage) -> Double? {
        switch message.arguments.first {
        case .float(let value): return value
        case .int(let value): return Double(value)
        default: return nil
        }
    }

    private func stringArg(_ message: OSCMessage) -> String? {
        if case .string(let value) = message.arguments.first { return value }
        return nil
    }

    private func boolArg(_ message: OSCMessage) -> Bool? {
        switch message.arguments.first {
        case .bool(let value): return value
        case .int(let value): return value != 0
        case .float(let value): return value >= 0.5
        default: return nil
        }
    }

    private func lightkeyCommands(for message: OSCMessage) -> [TriggerCommand] {
        // Convert arguments to [Double]
        let values = message.arguments.map { arg in
            switch arg {
            case .float(let value): return value
            case .int(let value): return Double(value)
            case .bool(let value): return value ? 1.0 : 0.0
            case .string: return 0.0 // Skip strings
            }
        }
        
        // Parse the Lightkey command
        guard let command = LightkeyOSC.parse(address: message.address, arguments: values) else {
            return []
        }
        
        // Map to TriggerCommand
        switch command {
        case .cue(_, _, let cue, .activate, _), .cue(_, _, let cue, .toggle, _):
            return [.cueNamed(cue)]
        case .master(let v):
            return [.grandMaster(v)]
        case .palette(let path, .activate), .palette(let path, .toggle):
            // path is never empty according to spec
            // Return the raw (unconverted) name for preset command
            // Extract the original component from the address before conversion
            let parts = message.address.split(separator: "/").map(String.init)
            let lastComponent = parts[parts.count - 2] // The path component just before the action
            return [.preset(lastComponent)]
        case .selectPage(let name, _):
            // Convert name to Int and return page command if valid
            if let pageNum = Int(name) {
                return [.page(pageNum)]
            }
            return []
        default:
            return []
        }
    }
}

public enum Feedback {
    public static func messages(for snapshot: EngineSnapshot) -> [OSCMessage] {
        var messages: [OSCMessage] = [
            OSCMessage(address: "/light/feedback/master", arguments: [.float(snapshot.grandMaster)]),
            OSCMessage(address: "/light/feedback/blackout", arguments: [.int(snapshot.blackout ? 1 : 0)]),
        ]
        if let page = snapshot.page {
            messages.append(OSCMessage(address: "/light/feedback/page", arguments: [.int(Int32(page))]))
        }
        for playback in snapshot.playbacks {
            let base = "/light/feedback/playback/\(playback.id)"
            messages.append(OSCMessage(address: base + "/active", arguments: [.int(playback.active ? 1 : 0)]))
            messages.append(OSCMessage(address: base + "/fader", arguments: [.float(playback.fader)]))
            messages.append(OSCMessage(address: base + "/cue", arguments: [.string(playback.cueName ?? "")]))
            messages.append(OSCMessage(address: base + "/progress", arguments: [.float(playback.fadeProgress)]))
        }
        return messages
    }
}
