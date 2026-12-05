import Foundation

public enum FadeTimeText {
    /// Seconds from text, or nil when it is not a valid non-negative time.
    public static func parse(_ text: String) -> Double? {
        let t = String(text.lowercased().filter { !$0.isWhitespace })
        var v: Double?
        if t.contains(":") {
            let parts = t.split(separator: ":", omittingEmptySubsequences: false)
            guard parts.count == 2, let m = Int(parts[0]), m >= 0,
                  let s = Double(parts[1]), s >= 0, s < 60 else { return nil }
            v = Double(m) * 60 + s
        } else if t.hasSuffix("ms") {
            v = Double(t.dropLast(2)).map { $0 / 1000 }
        } else if t.hasSuffix("s") {
            v = Double(t.dropLast())
        } else if t.hasSuffix("m") {
            v = Double(t.dropLast()).map { $0 * 60 }
        } else {
            v = Double(t)
        }
        guard let value = v, value.isFinite, value >= 0 else { return nil }
        return value
    }

    /// Short display text for a fade time.
    public static func format(_ seconds: Double) -> String {
        if !(seconds > 0) { return "0s" }
        if seconds < 60 {
            let r = (seconds * 10).rounded() / 10
            if r == r.rounded() { return "\(Int(r))s" }
            return String(format: "%.1fs", r)
        }
        let total = Int(seconds.rounded())
        return "\(total / 60):" + String(format: "%02d", total % 60)
    }
}
