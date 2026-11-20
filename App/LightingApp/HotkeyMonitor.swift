import AppKit
import ApplicationServices
import LightEngine

enum HotkeyAccess {
    static var trusted: Bool { AXIsProcessTrusted() }

    static func prompt() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let options = [key: true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }
}

enum HotkeyStore {
    static var url: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Lighting/Hotkeys.json")
    }

    static func load() -> [HotkeyBinding] {
        guard let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([HotkeyBinding].self, from: data)) ?? []
    }

    static func save(_ bindings: [HotkeyBinding]) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(bindings).write(to: url)
    }
}

extension HotkeyChord {
    init?(event: NSEvent) {
        guard let key = Self.keyName(event) else { return nil }
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        self.init(
            key: key,
            command: flags.contains(.command),
            option: flags.contains(.option),
            shift: flags.contains(.shift),
            control: flags.contains(.control)
        )
    }

    private static func keyName(_ event: NSEvent) -> String? {
        switch event.keyCode {
        case 49: return "space"
        case 36, 76: return "return"
        case 53: return "escape"
        case 48: return "tab"
        case 123: return "left"
        case 124: return "right"
        case 125: return "down"
        case 126: return "up"
        case 122: return "f1"
        case 120: return "f2"
        case 99: return "f3"
        case 118: return "f4"
        case 96: return "f5"
        case 97: return "f6"
        case 98: return "f7"
        case 100: return "f8"
        case 101: return "f9"
        case 109: return "f10"
        case 103: return "f11"
        case 111: return "f12"
        default:
            let raw = event.charactersIgnoringModifiers?.lowercased() ?? ""
            let trimmed = raw.trimmingCharacters(in: .controlCharacters)
            guard let first = trimmed.first, first.isLetter || first.isNumber || first.isPunctuation else { return nil }
            return String(first)
        }
    }
}
