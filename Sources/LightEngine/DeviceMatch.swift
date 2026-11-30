import Foundation

public enum DeviceMatch {
    public static func normalized(_ name: String) -> String {
        var words = name.lowercased().split(whereSeparator: { $0.isWhitespace }).map(String.init)
        while let last = words.last, last.allSatisfy({ $0.isNumber }) || last == "port" || last == "midi" {
            words.removeLast()
        }
        return words.joined(separator: " ")
    }
    public static func match(saved: String, ports: [String]) -> String? {
        if let p = ports.first(where: { $0 == saved }) { return p }
        if let p = ports.first(where: { $0.lowercased() == saved.lowercased() }) { return p }
        let s = normalized(saved)
        if s.isEmpty { return nil }
        if let p = ports.first(where: { normalized($0) == s }) { return p }
        return ports.first { p in
            let n = normalized(p)
            return !n.isEmpty && (n.hasPrefix(s) || s.hasPrefix(n))
        }
    }
}
