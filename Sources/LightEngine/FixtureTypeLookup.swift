import Foundation

public enum FixtureTypeLookup {
    /// `text` lowercased with every space, "-", "_" and "." removed.
    public static func key(_ text: String) -> String {
        let dropped: Set<Character> = [" ", "-", "_", "."]
        return String(text.lowercased().filter { !dropped.contains($0) })
    }

    /// One fixture type for a loose query, or nil.
    public static func find(_ query: String, in types: [FixtureType]) -> FixtureType? {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if let exact = types.first(where: { $0.id == trimmed }) { return exact }
        let k = key(trimmed)
        if k.isEmpty { return nil }
        let byName = types.filter { key($0.name) == k || key($0.id) == k }
        if byName.count == 1 { return byName[0] }
        if byName.count > 1 { return nil }
        let byMaker = types.filter { key(($0.manufacturer ?? "") + $0.name) == k }
        return byMaker.count == 1 ? byMaker[0] : nil
    }

    /// Types whose key(name) or key(id) contains key(query), in input order.
    public static func search(_ query: String, in types: [FixtureType]) -> [FixtureType] {
        let k = key(query)
        if k.isEmpty { return [] }
        return types.filter { key($0.name).contains(k) || key($0.id).contains(k) }
    }
}
