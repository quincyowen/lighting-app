import Foundation

public enum FixtureTypeLookup {
    /// `text` lowercased with every space, "-", "_" and "." removed.
    public static func key(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let components = trimmed.components(separatedBy: CharacterSet(charactersIn: " -_."))
        return components.joined()
    }
    
    /// One fixture type for a loose query, or nil.
    public static func find(_ query: String, in types: [FixtureType]) -> FixtureType? {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Check by exact ID match
        if let exactMatch = types.first(where: { $0.id == trimmed }) {
            return exactMatch
        }
        
        let k = key(trimmed)
        if k.isEmpty {
            return nil
        }
        
        // Check by name or ID key match
        let byName = types.filter { key($0.name) == k || key($0.id) == k }
        if byName.count == 1 {
            return byName.first
        } else if byName.count > 1 {
            return nil
        }
        
        // Check by manufacturer + name key match
        let byMaker = types.filter { key(($0.manufacturer ?? "") + $0.name) == k }
        if byMaker.count == 1 {
            return byMaker.first
        }
        
        return nil
    }
    
    /// Types whose key(name) or key(id) contains key(query), in input order.
    public static func search(_ query: String, in types: [FixtureType]) -> [FixtureType] {
        let k = key(query)
        if k.isEmpty {
            return []
        }
        
        return types.filter { key($0.name).contains(k) || key($0.id).contains(k) }
    }
}
