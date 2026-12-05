import Foundation

public enum SongSectionLabel {
    /// Full section name, e.g. "V1" -> "Verse 1", "pc" -> "Pre-Chorus", "C2" -> "Chorus 2".
    public static func expand(_ label: String) -> String {
        let t = label.trimmingCharacters(in: .whitespaces)
        var chars = Array(t)
        var digits: [Character] = []
        while let last = chars.last, last.isASCII, last.isNumber {
            digits.insert(last, at: 0)
            chars.removeLast()
        }
        let word = String(chars).trimmingCharacters(in: .whitespaces).lowercased()
        var name = ""
        switch word {
        case "v", "vs", "verse": name = "Verse"
        case "pc", "pre", "prechorus", "pre-chorus": name = "Pre-Chorus"
        case "c", "ch", "chorus": name = "Chorus"
        case "b", "br", "bridge": name = "Bridge"
        case "i", "in", "intro": name = "Intro"
        case "o", "out", "outro", "end", "ending": name = "Outro"
        case "tg", "tag": name = "Tag"
        case "inst", "instrumental": name = "Instrumental"
        case "it", "interlude": name = "Interlude"
        case "turn", "turnaround": name = "Turnaround"
        default: return t
        }
        return digits.isEmpty ? name : name + " " + String(digits)
    }

    /// Default energy 0...1 for a (short or full) section label.
    public static func defaultEnergy(_ label: String) -> Double {
        var name = expand(label)
        let parts = name.split(separator: " ")
        if parts.count > 1, let last = parts.last, Int(last) != nil {
            name = parts.dropLast().joined(separator: " ")
        }
        switch name {
        case "Intro": return 0.3
        case "Verse": return 0.4
        case "Pre-Chorus": return 0.55
        case "Chorus": return 0.75
        case "Bridge": return 0.9
        case "Tag": return 0.6
        case "Instrumental": return 0.65
        case "Interlude": return 0.45
        case "Turnaround": return 0.5
        case "Outro": return 0.25
        default: return 0.5
        }
    }
}
