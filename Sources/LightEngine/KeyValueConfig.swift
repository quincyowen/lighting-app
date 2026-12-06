import Foundation

public struct ConfigParse: Equatable {
    public var values: [String: String]
    public var errors: [String]

    public init(values: [String: String], errors: [String]) {
        self.values = values
        self.errors = errors
    }
}

public enum KeyValueConfig {
    private static func goodKey(_ k: String) -> Bool {
        if k.isEmpty { return false }
        for u in k.unicodeScalars {
            let v = u.value
            let ok = (97...122).contains(v) || (48...57).contains(v) || u == "_" || u == "-" || u == "."
            if !ok { return false }
        }
        return true
    }

    public static func parse(_ text: String) -> ConfigParse {
        var values: [String: String] = [:]
        var errors: [String] = []
        for (i, raw) in text.components(separatedBy: "\n").enumerated() {
            let n = i + 1
            let line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty || line.hasPrefix("#") || line.hasPrefix(";") { continue }
            guard let eq = line.firstIndex(of: "=") else {
                errors.append("line \(n): missing =")
                continue
            }
            let key = String(line[..<eq]).trimmingCharacters(in: .whitespaces).lowercased()
            guard goodKey(key) else {
                errors.append("line \(n): bad key")
                continue
            }
            var value = String(line[line.index(after: eq)...]).trimmingCharacters(in: .whitespaces)
            if value.count >= 2 && value.hasPrefix("\"") && value.hasSuffix("\"") {
                value = String(value.dropFirst().dropLast())
            } else if let r = value.range(of: " #") {
                value = String(value[..<r.lowerBound]).trimmingCharacters(in: .whitespaces)
            }
            if values[key] != nil { errors.append("line \(n): duplicate key \(key)") }
            values[key] = value
        }
        return ConfigParse(values: values, errors: errors)
    }
}
