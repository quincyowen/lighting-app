import Foundation

public enum DuplicateNames {
    private static func key(_ s: String) -> String { s.trimmingCharacters(in: .whitespaces).lowercased() }
    public static func duplicates(_ names: [String]) -> [String] {
        var counts: [String: Int] = [:]
        for n in names {
            let k = key(n)
            if !k.isEmpty { counts[k, default: 0] += 1 }
        }
        return counts.filter { $0.value >= 2 }.map { $0.key }.sorted()
    }
    public static func isUnique(_ name: String, in names: [String]) -> Bool {
        let k = key(name)
        if k.isEmpty { return false }
        return !names.contains { key($0) == k }
    }
}
