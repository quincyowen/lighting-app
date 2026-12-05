import Foundation

public enum FadeTimeText {
    /// Seconds from text, or nil when it is not a valid non-negative time.
    public static func parse(_ text: String) -> Double? {
        let t = text.lowercased().filter { !$0.isWhitespace }
        
        if t.contains(":") {
            let parts = t.split(separator: ":")
            guard parts.count == 2 else { return nil }
            
            guard let m = Int(parts[0]), m >= 0 else { return nil }
            guard let s = Double(parts[1]), 0 <= s && s < 60 else { return nil }
            
            return Double(m) * 60 + s
        } else if t.hasSuffix("ms") {
            let value = t.dropLast(2)
            guard let v = Double(value) else { return nil }
            return v / 1000
        } else if t.hasSuffix("s") {
            let value = t.dropLast()
            guard let v = Double(value) else { return nil }
            return v
        } else if t.hasSuffix("m") {
            let value = t.dropLast()
            guard let v = Double(value) else { return nil }
            return v * 60
        } else {
            guard let v = Double(t) else { return nil }
            return v
        }
    }
    
    /// Short display text for a fade time.
    public static func format(_ seconds: Double) -> String {
        if !(seconds > 0) {
            return "0s"
        }
        
        if seconds < 60 {
            let r = (seconds * 10).rounded() / 10
            if r == r.rounded() {
                return "\(Int(r))s"
            } else {
                return String(format: "%.1fs", r)
            }
        } else {
            let total = Int(seconds.rounded())
            return "\(total / 60):" + String(format: "%02d", total % 60)
        }
    }
}
