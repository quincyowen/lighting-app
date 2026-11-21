import Foundation

/// A computer key, with the modifiers that have to be down with it.
public struct HotkeyChord: Codable, Equatable, Hashable {
    public var key: String
    public var command: Bool
    public var option: Bool
    public var shift: Bool
    public var control: Bool

    public init(key: String, command: Bool = false, option: Bool = false, shift: Bool = false, control: Bool = false) {
        self.key = key.lowercased()
        self.command = command
        self.option = option
        self.shift = shift
        self.control = control
    }

    public var label: String {
        var parts: [String] = []
        if control { parts.append("⌃") }
        if option { parts.append("⌥") }
        if shift { parts.append("⇧") }
        if command { parts.append("⌘") }
        parts.append(HotkeyChord.displayName(key))
        return parts.joined()
    }

    public static func displayName(_ key: String) -> String {
        switch key.lowercased() {
        case "space": return "Space"
        case "return": return "Return"
        case "escape": return "Esc"
        case "tab": return "Tab"
        case "left", "right", "up", "down": return key.prefix(1).uppercased() + key.dropFirst()
        default: return key.count == 1 ? key.uppercased() : key.uppercased()
        }
    }
}

public enum HotkeyMode: String, Codable, Equatable, CaseIterable {
    /// Key down runs the action once.
    case press
    /// Key down starts the action. Key up stops it.
    case hold
    /// Key down flips the action on or off.
    case toggle
}

public enum HotkeyAction: String, Codable, Equatable, CaseIterable {
    case go, back, release, flash, toggle, temp, swap
    case blackout, grandMaster
    case selectGroup
    case effect
    case macro
    case cue
    case preset
    case fader
}

/// Where a control binding listens. Keyboard bindings stay the default so older show files still load.
public enum ControlInput: String, Codable, Equatable {
    case key, midiNote, midiCC, osc, companion
}

public enum ControlSource: Equatable {
    case key(HotkeyChord)
    case midiNote(channel: Int, number: Int)
    case midiCC(channel: Int, number: Int)
    case osc(String)
    case companion(String)
}

/// One saved key. The show file stores the list. An empty list means "use the global default set".
public struct HotkeyBinding: Codable, Equatable, Identifiable {
    public var id: String
    public var chord: HotkeyChord
    public var mode: HotkeyMode
    public var action: HotkeyAction
    public var playbackID: String?
    public var cueID: String?
    public var groupID: String?
    public var effectID: String?
    public var presetID: String?
    /// Grand-master level used by a grand-master hotkey. Nil means full on press and zero while held.
    public var level: Double?
    public var input: ControlInput
    public var midiChannel: Int?
    public var midiNumber: Int?
    public var oscAddress: String?
    public var companionButton: String?
    /// When set, the key only runs while this live page is showing.
    public var livePage: Int?

    public init(
        id: String,
        chord: HotkeyChord,
        mode: HotkeyMode,
        action: HotkeyAction,
        playbackID: String? = nil,
        cueID: String? = nil,
        groupID: String? = nil,
        effectID: String? = nil,
        presetID: String? = nil,
        level: Double? = nil,
        input: ControlInput = .key,
        midiChannel: Int? = nil,
        midiNumber: Int? = nil,
        oscAddress: String? = nil,
        companionButton: String? = nil,
        livePage: Int? = nil
    ) {
        self.id = id
        self.chord = chord
        self.mode = mode
        self.action = action
        self.playbackID = playbackID
        self.cueID = cueID
        self.groupID = groupID
        self.effectID = effectID
        self.presetID = presetID
        self.level = level
        self.input = input
        self.midiChannel = midiChannel
        self.midiNumber = midiNumber
        self.oscAddress = oscAddress
        self.companionButton = companionButton
        self.livePage = livePage
    }

    public var inputLabel: String {
        switch input {
        case .key:
            return chord.label
        case .midiNote:
            return "Note \(midiChannel ?? 1).\(midiNumber ?? 0)"
        case .midiCC:
            return "CC \(midiChannel ?? 1).\(midiNumber ?? 0)"
        case .osc:
            return oscAddress ?? "OSC"
        case .companion:
            return "Deck \(companionButton ?? "")"
        }
    }

    public func matches(_ source: ControlSource) -> Bool {
        switch (input, source) {
        case (.key, .key(let chord)):
            return self.chord == chord
        case (.midiNote, .midiNote(let channel, let number)):
            return midiChannel == channel && midiNumber == number
        case (.midiCC, .midiCC(let channel, let number)):
            return midiChannel == channel && midiNumber == number
        case (.osc, .osc(let address)):
            return oscAddress == address
        case (.companion, .companion(let button)):
            return companionButton == button
        default:
            return false
        }
    }

    public func sameTarget(as other: HotkeyLearn) -> Bool {
        action == other.action
            && playbackID == other.playbackID
            && cueID == other.cueID
            && groupID == other.groupID
            && effectID == other.effectID
            && presetID == other.presetID
    }

    public var summary: String {
        switch action {
        case .go: return "Go \(playbackID ?? "")"
        case .back: return "Back \(playbackID ?? "")"
        case .release: return "Release \(playbackID ?? "")"
        case .flash: return "Flash \(playbackID ?? "")"
        case .toggle: return "Toggle \(playbackID ?? "")"
        case .temp: return "Temp \(playbackID ?? "")"
        case .swap: return "Swap \(playbackID ?? "")"
        case .blackout: return "Blackout"
        case .grandMaster: return "Grand master"
        case .selectGroup: return "Select \(groupID ?? "group")"
        case .effect: return "Effect \(effectID ?? "")"
        case .macro: return "Macro \(cueID ?? "")"
        case .cue: return "Cue \(cueID ?? "")"
        case .preset: return "Preset \(presetID ?? "")"
        case .fader: return "Fader \(playbackID ?? "")"
        }
    }

    private enum CodingKeys: String, CodingKey {
        case id, chord, mode, action, playbackID, cueID, groupID, effectID, presetID, level
        case input, midiChannel, midiNumber, oscAddress, companionButton, livePage
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        chord = try c.decodeIfPresent(HotkeyChord.self, forKey: .chord) ?? HotkeyChord(key: "")
        mode = try c.decodeIfPresent(HotkeyMode.self, forKey: .mode) ?? .press
        action = try c.decode(HotkeyAction.self, forKey: .action)
        playbackID = try c.decodeIfPresent(String.self, forKey: .playbackID)
        cueID = try c.decodeIfPresent(String.self, forKey: .cueID)
        groupID = try c.decodeIfPresent(String.self, forKey: .groupID)
        effectID = try c.decodeIfPresent(String.self, forKey: .effectID)
        presetID = try c.decodeIfPresent(String.self, forKey: .presetID)
        level = try c.decodeIfPresent(Double.self, forKey: .level)
        input = try c.decodeIfPresent(ControlInput.self, forKey: .input) ?? .key
        midiChannel = try c.decodeIfPresent(Int.self, forKey: .midiChannel)
        midiNumber = try c.decodeIfPresent(Int.self, forKey: .midiNumber)
        oscAddress = try c.decodeIfPresent(String.self, forKey: .oscAddress)
        companionButton = try c.decodeIfPresent(String.self, forKey: .companionButton)
        livePage = try c.decodeIfPresent(Int.self, forKey: .livePage)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(chord, forKey: .chord)
        try c.encode(mode, forKey: .mode)
        try c.encode(action, forKey: .action)
        try c.encodeIfPresent(playbackID, forKey: .playbackID)
        try c.encodeIfPresent(cueID, forKey: .cueID)
        try c.encodeIfPresent(groupID, forKey: .groupID)
        try c.encodeIfPresent(effectID, forKey: .effectID)
        try c.encodeIfPresent(presetID, forKey: .presetID)
        try c.encodeIfPresent(level, forKey: .level)
        if input != .key { try c.encode(input, forKey: .input) }
        try c.encodeIfPresent(midiChannel, forKey: .midiChannel)
        try c.encodeIfPresent(midiNumber, forKey: .midiNumber)
        try c.encodeIfPresent(oscAddress, forKey: .oscAddress)
        try c.encodeIfPresent(companionButton, forKey: .companionButton)
        try c.encodeIfPresent(livePage, forKey: .livePage)
    }
}

public struct HotkeyLearn: Equatable {
    public var action: HotkeyAction
    public var mode: HotkeyMode
    public var playbackID: String?
    public var cueID: String?
    public var groupID: String?
    public var effectID: String?
    public var presetID: String?
    public var level: Double?
    /// When set, the next capture replaces every binding already on this item.
    public var replace: Bool

    public init(
        action: HotkeyAction,
        mode: HotkeyMode = .press,
        playbackID: String? = nil,
        cueID: String? = nil,
        groupID: String? = nil,
        effectID: String? = nil,
        presetID: String? = nil,
        level: Double? = nil,
        replace: Bool = false
    ) {
        self.action = action
        self.mode = mode
        self.playbackID = playbackID
        self.cueID = cueID
        self.groupID = groupID
        self.effectID = effectID
        self.presetID = presetID
        self.level = level
        self.replace = replace
    }
}

public enum HotkeyConflict: Equatable {
    /// Two hotkeys use the same chord.
    case duplicate(HotkeyChord)
    /// macOS or this app already uses the chord.
    case reserved(HotkeyChord, String)
}

public enum HotkeyMap {
    /// Chords this app or macOS already claims. Assigning one still saves, and the map marks it.
    public static let reserved: [(HotkeyChord, String)] = [
        (HotkeyChord(key: "q", command: true), "Quit"),
        (HotkeyChord(key: "w", command: true), "Close window"),
        (HotkeyChord(key: "h", command: true), "Hide"),
        (HotkeyChord(key: "m", command: true), "Minimize"),
        (HotkeyChord(key: "tab", command: true), "Switch application"),
        (HotkeyChord(key: "space", command: true), "Spotlight"),
        (HotkeyChord(key: "escape", command: true, option: true), "Force Quit"),
        (HotkeyChord(key: "n", command: true), "New Show"),
        (HotkeyChord(key: "o", command: true), "Open"),
        (HotkeyChord(key: "s", command: true), "Save"),
        (HotkeyChord(key: "s", command: true, shift: true), "Save As"),
        (HotkeyChord(key: "l", command: true), "Lock"),
        (HotkeyChord(key: "space"), "Live GO"),
    ]

    public static func conflicts(in bindings: [HotkeyBinding]) -> [HotkeyConflict] {
        var found: [HotkeyConflict] = []
        var seen: [String: (HotkeyChord, Int)] = [:]
        for binding in bindings where binding.input == .key {
            let key = "\(binding.livePage ?? -1)|\(binding.chord.label)"
            seen[key] = (binding.chord, (seen[key]?.1 ?? 0) + 1)
            if let reason = reserved.first(where: { $0.0 == binding.chord })?.1 {
                found.append(.reserved(binding.chord, reason))
            }
        }
        for (_, pair) in seen where pair.1 > 1 {
            found.append(.duplicate(pair.0))
        }
        return found
    }

    /// Show bindings win. An empty show list uses the global default set.
    public static func resolved(show: [HotkeyBinding], defaults: [HotkeyBinding]) -> [HotkeyBinding] {
        show.isEmpty ? defaults : show
    }

    public static func commands(
        for binding: HotkeyBinding,
        down: Bool,
        latched: inout Set<String>
    ) -> [TriggerCommand] {
        switch binding.mode {
        case .press:
            guard down else { return [] }
            return once(binding, down: true)
        case .hold:
            return once(binding, down: down)
        case .toggle:
            guard down else { return [] }
            let turningOn = !latched.contains(binding.id)
            if turningOn { latched.insert(binding.id) } else { latched.remove(binding.id) }
            return once(binding, down: turningOn)
        }
    }

    private static func once(_ binding: HotkeyBinding, down: Bool) -> [TriggerCommand] {
        switch binding.action {
        case .go:
            guard let id = binding.playbackID else { return [] }
            return down ? [.go(id)] : [.release(id)]
        case .back:
            guard down, let id = binding.playbackID else { return [] }
            return [.back(id)]
        case .release:
            guard down, let id = binding.playbackID else { return [] }
            return [.release(id)]
        case .flash:
            guard let id = binding.playbackID else { return [] }
            return [.flash(id, down)]
        case .toggle:
            guard down, let id = binding.playbackID else { return [] }
            return [.toggle(id)]
        case .temp:
            guard let id = binding.playbackID else { return [] }
            return [.temp(id, down)]
        case .swap:
            guard down, let id = binding.playbackID else { return [] }
            return [.swap(id)]
        case .blackout:
            return [.blackout(down)]
        case .grandMaster:
            let held = binding.level ?? 0
            return [.grandMaster(down ? held : 1)]
        case .selectGroup:
            guard down, let id = binding.groupID else { return [] }
            return [.selectGroup(id)]
        case .effect:
            guard let id = binding.effectID else { return [] }
            return [.effect(id, down)]
        case .macro:
            guard down, let id = binding.cueID else { return [] }
            return [.macro(id)]
        case .cue:
            guard let id = binding.cueID else { return [] }
            if down { return [.cueNamed(id)] }
            return binding.playbackID.map { [.release($0)] } ?? []
        case .preset:
            guard down, let id = binding.presetID else { return [] }
            return [.preset(id)]
        case .fader:
            guard let id = binding.playbackID else { return [] }
            return [.fader(id, binding.level ?? (down ? 1 : 0))]
        }
    }
}

public struct HotkeyRouter {
    public var bindings: [HotkeyBinding]
    public var learning: HotkeyLearn?
    public var locked: Bool
    public var latch: Set<String> = []

    public init(bindings: [HotkeyBinding] = [], locked: Bool = false) {
        self.bindings = bindings
        self.locked = locked
    }

    public mutating func replace(_ bindings: [HotkeyBinding], locked: Bool) {
        self.bindings = bindings
        self.locked = locked
        learning = nil
        latch.removeAll()
    }

    public mutating func learn(_ request: HotkeyLearn) {
        guard !locked else { return }
        learning = request
    }

    public mutating func cancelLearn() {
        learning = nil
    }

    /// Stores the next key, MIDI note, MIDI CC, OSC address, or Stream Deck button. Key-up and a locked map do nothing.
    public mutating func capture(_ source: ControlSource, down: Bool) -> Bool {
        guard down, let pending = learning, !locked else { return false }
        if pending.replace {
            bindings.removeAll { $0.sameTarget(as: pending) }
        } else {
            bindings.removeAll { $0.sameTarget(as: pending) && $0.matches(source) }
        }
        if case .key(let chord) = source {
            bindings.removeAll { $0.input == .key && $0.chord == chord }
        }
        bindings.append(binding(pending, source: source))
        learning = nil
        return true
    }

    public mutating func clear(matching pending: HotkeyLearn) {
        guard !locked else { return }
        bindings.removeAll { $0.sameTarget(as: pending) }
        learning = nil
    }

    public mutating func commands(for chord: HotkeyChord, down: Bool, page: Int? = nil) -> [TriggerCommand] {
        commands(matching: .key(chord), down: down, value: nil, page: page)
    }

    public mutating func commands(matching source: ControlSource, down: Bool, value: Double?, page: Int? = nil) -> [TriggerCommand] {
        bindings.filter { binding in
            guard binding.matches(source) else { return false }
            if let livePage = binding.livePage, livePage != page { return false }
            return true
        }.flatMap { binding in
            if let value, binding.input == .midiCC, binding.action == .fader || binding.action == .grandMaster {
                if binding.action == .fader, let id = binding.playbackID {
                    return [TriggerCommand.fader(id, value)]
                }
                return [TriggerCommand.grandMaster(value)]
            }
            return HotkeyMap.commands(for: binding, down: down, latched: &latch)
        }
    }

    private func binding(_ pending: HotkeyLearn, source: ControlSource) -> HotkeyBinding {
        var chord = HotkeyChord(key: "")
        var channel: Int?
        var number: Int?
        var address: String?
        var button: String?
        let input: ControlInput
        switch source {
        case .key(let value):
            input = .key
            chord = value
        case .midiNote(let midiChannel, let midiNumber):
            input = .midiNote
            channel = midiChannel
            number = midiNumber
        case .midiCC(let midiChannel, let midiNumber):
            input = .midiCC
            channel = midiChannel
            number = midiNumber
        case .osc(let value):
            input = .osc
            address = value
        case .companion(let value):
            input = .companion
            button = value
        }
        return HotkeyBinding(
            id: "ctl-\(UUID().uuidString.prefix(8))",
            chord: chord,
            mode: pending.mode,
            action: pending.action,
            playbackID: pending.playbackID,
            cueID: pending.cueID,
            groupID: pending.groupID,
            effectID: pending.effectID,
            presetID: pending.presetID,
            level: pending.level,
            input: input,
            midiChannel: channel,
            midiNumber: number,
            oscAddress: address,
            companionButton: button
        )
    }

    public func conflicts() -> [HotkeyConflict] {
        HotkeyMap.conflicts(in: bindings)
    }
}
