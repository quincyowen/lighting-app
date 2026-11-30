import Foundation

public enum PresetOverlap {
    /// fixture id → property names set by both a and b, sorted. Fixtures with no shared property are left out.
    public static func overlap(_ a: [String: Set<String>], _ b: [String: Set<String>]) -> [String: [String]]
    {
        var result: [String: [String]] = [:]
        
        for (fixture, propertiesA) in a {
            if let propertiesB = b[fixture] {
                let shared = propertiesA.intersection(propertiesB)
                if !shared.isEmpty {
                    result[fixture] = Array(shared).sorted()
                }
            }
        }
        
        return result
    }
    
    /// Name of the preset that wins a property: the LAST preset in activation order that sets it for that fixture.
    public static func winner(fixture: String, property: String, presets: [(name: String, values: [String: Set<String>])]) -> String?
    {
        // Walk presets from last to first
        for (name, values) in presets.reversed() {
            if let fixtureValues = values[fixture], fixtureValues.contains(property) {
                return name
            }
        }
        
        return nil
    }
}