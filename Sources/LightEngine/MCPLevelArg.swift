import Foundation

public enum MCPLevelArg {
    /// A 0...1 level from text, or nil when the text is not a level.
    public static func parse(_ text: String) -> Double? {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if t.isEmpty {
            return nil
        }
        
        if t == "full" || t == "on" {
            return 1.0
        } else if t == "out" || t == "off" {
            return 0.0
        } else if t.hasSuffix("%") {
            let percentText = t.dropLast().trimmingCharacters(in: .whitespaces)
            guard let v = Double(percentText), v.isFinite else {
                return nil
            }
            return min(max(v / 100, 0), 1)
        } else {
            guard let v = Double(t), v.isFinite else {
                return nil
            }
            return min(max(v > 1 ? v / 100 : v, 0), 1)
        }
    }
    
    /// A 0...1 level as a whole percent such as "50%" (the level is clamped to 0...1 first).
    public static func percent(_ level: Double) -> String {
        let c = min(max(level, 0), 1)
        return "\(Int((c * 100).rounded()))%"
    }
}
