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
    /// Grand-master level used by a grand-master hotkey. Nil means full on press and zero while held.
    public var level: Double?

    public init(
        id: String,
        chord: HotkeyChord,
        mode: HotkeyMode,
        action: HotkeyAction,
        playbackID: String? = nil,
        cueID: String? = nil,
        groupID: String? = nil,
        effectID: String? = nil,
        level: Double? = nil
    ) {
        self.id = id
        self.chord = chord
        self.mode = mode
        self.action = action
        self.playbackID = playbackID
        self.cueID = cueID
        self.groupID = groupID
        self.effectID = effectID
        self.level = level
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
        }
    }
}

public struct HotkeyLearn: Equatable {
    public var action: HotkeyAction
    public var mode: HotkeyMode
    public var playbackID: String?
    public var cueID: String?
    public var groupID: String?
    public var effectID: String?
    public var level: Double?

    public init(
        action: HotkeyAction,
        mode: HotkeyMode = .press,
        playbackID: String? = nil,
        cueID: String? = nil,
        groupID: String? = nil,
        effectID: String? = nil,
        level: Double? = nil
    ) {
        self.action = action
        self.mode = mode
        self.playbackID = playbackID
        self.cueID = cueID
        self.groupID = groupID
        self.effectID = effectID
        self.level = level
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
        var seen: [HotkeyChord: Int] = [:]
        for binding in bindings {
            seen[binding.chord, default: 0] += 1
            if let reason = reserved.first(where: { $0.0 == binding.chord })?.1 {
                found.append(.reserved(binding.chord, reason))
            }
        }
        for (chord, count) in seen where count > 1 {
            found.append(.duplicate(chord))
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

    /// Stores the chord for the armed action. Key up is ignored. A locked map does not change.
    public mutating func capture(_ chord: HotkeyChord, down: Bool) -> Bool {
        guard down, let pending = learning, !locked else { return false }
        bindings.removeAll { $0.chord == chord }
        let id = "hk-\(chord.label)-\(pending.action.rawValue)"
        bindings.append(HotkeyBinding(
            id: id,
            chord: chord,
            mode: pending.mode,
            action: pending.action,
            playbackID: pending.playbackID,
            cueID: pending.cueID,
            groupID: pending.groupID,
            effectID: pending.effectID,
            level: pending.level
        ))
        learning = nil
        return true
    }

    public mutating func commands(for chord: HotkeyChord, down: Bool) -> [TriggerCommand] {
        bindings.filter { $0.chord == chord }.flatMap { binding in
            HotkeyMap.commands(for: binding, down: down, latched: &latch)
        }
    }

    public func conflicts() -> [HotkeyConflict] {
        HotkeyMap.conflicts(in: bindings)
    }
}
