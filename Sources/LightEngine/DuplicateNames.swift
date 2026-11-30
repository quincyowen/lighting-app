import Foundation

public enum DuplicateNames {
    private static func key(_ name: String) -> String {
        return name.trimmingCharacters(in: .whitespaces).lowercased()
    }

    public static func duplicates(_ names: [String]) -> [String] {
        var nameCount: [String: Int] = [:]
        for name in names {
            let key = key(name)
            if !key.isEmpty {
                nameCount[key, default: 0] += 1
            }
        }
        return nameCount.filter { $0.value >= 2 }.keys.sorted()
    }

    public static func isUnique(_ name: String, in names: [String]) -> Bool {
        let key = key(name)
        if key.isEmpty {
            return false
        }
        return names.allSatisfy { key(name) != key($0) }
    }
}
