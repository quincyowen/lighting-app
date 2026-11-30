import Foundation

public enum MIDIChannelText {
    public static func text(_ channel: Int) -> String {
        if channel == 0 { return "Omni" }
        return (1...16).contains(channel) ? "Ch \(channel)" : "Invalid"
    }
    public static func parse(_ text: String) -> Int? {
        var t = text.trimmingCharacters(in: .whitespaces).lowercased()
        if t == "omni" { return 0 }
        if t.hasPrefix("ch") { t = String(t.dropFirst(2)).trimmingCharacters(in: .whitespaces) }
        guard let n = Int(t), (1...16).contains(n) else { return nil }
        return n
    }
}
