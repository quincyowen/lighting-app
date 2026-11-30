import Foundation

public struct SwapResult: Equatable {
    public var mapped: [String: Double]
    public var dropped: [String]
    public init(mapped: [String: Double], dropped: [String]) {
        self.mapped = mapped
        self.dropped = dropped
    }
}

public enum FixtureSwap {
    /// lowercased alias → canonical name
    public static let aliases: [String: String] = [
        "intensity": "dimmer",
        "dim": "dimmer",
        "master": "dimmer",
        "r": "red",
        "g": "green",
        "b": "blue",
        "w": "white",
        "a": "amber"
    ]
    
    public static func canonical(_ name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        let lowercased = trimmed.lowercased()
        return aliases[lowercased] ?? lowercased
    }
    
    public static func map(values: [String: Double], to attributes: [String]) -> SwapResult {
        let sortedKeys = values.keys.sorted()
        var mapped: [String: Double] = [:]
        var dropped: [String] = []
        
        for key in sortedKeys {
            let canonicalKey = canonical(key)
            
            // Find all attributes with matching canonical name
            let matchingAttributes = attributes.filter { canonical($0) == canonicalKey }
            
            // If we found matching attributes, assign the value to ALL of them that don't have a value yet
            if !matchingAttributes.isEmpty {
                var assigned = false
                for attribute in matchingAttributes {
                    if mapped[attribute] == nil {
                        mapped[attribute] = values[key]
                        assigned = true
                    }
                }
                
                // If no attribute was assigned (all had values), then drop this source key
                if !assigned {
                    dropped.append(key)
                }
            } else {
                dropped.append(key)
            }
        }
        
        return SwapResult(mapped: mapped, dropped: dropped.sorted())
    }
}