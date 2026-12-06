import Foundation

public enum MCPEnumArg {
    private static func norm(_ s: String) -> String {
        var t = s.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        for ch in [" ", "-", "_"] { t = t.replacingOccurrences(of: ch, with: "") }
        return t
    }

    public static func parse(_ value: Any?, allowed: [String]) -> String? {
        guard let s = value as? String else { return nil }
        let t = norm(s)
        if t.isEmpty { return nil }
        for word in allowed where norm(word) == t { return word }
        return nil
    }
}
