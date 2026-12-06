import Foundation

public enum MCPRangeArg {
    public static func parse(_ value: Any?, lo: Double, hi: Double) -> Double? {
        if value is Bool { return nil }
        var n: Double?
        if let i = value as? Int { n = Double(i) }
        else if let d = value as? Double { n = d }
        else if let s = value as? String { n = Double(s.trimmingCharacters(in: .whitespacesAndNewlines)) }
        guard let x = n, x.isFinite, lo <= x, x <= hi else { return nil }
        return x
    }

    private static func fmt(_ x: Double) -> String {
        if x == x.rounded() && abs(x) < 1e9 { return String(Int(x)) }
        return String(x)
    }

    public static func error(name: String, lo: Double, hi: Double) -> String {
        "\(name) must be between \(fmt(lo)) and \(fmt(hi))"
    }
}
