import Foundation

public enum OffWhenOverridden {
    /// owners: attribute key → id of the cue currently winning it.
    /// cueAttributes: id of each running cue that has the option on → the attribute keys it stores.
    /// Returns ids of cues to release, sorted.
    public static func toRelease(owners: [String: String], cueAttributes: [String: Set<String>]) -> [String] {
        var result: [String] = []
        
        for (cueId, attributes) in cueAttributes {
            // Cues with an empty attribute set are never released
            if attributes.isEmpty {
                continue
            }
            
            // Check if all attributes are overridden by other cues
            var allOverridden = true
            for attribute in attributes {
                if let owner = owners[attribute], owner != cueId {
                    // Attribute is overridden by another cue
                    continue
                } else {
                    // Either no owner or owner is this cue itself
                    allOverridden = false
                    break
                }
            }
            
            if allOverridden {
                result.append(cueId)
            }
        }
        
        return result.sorted()
    }
    
    /// The attributes a cue still wins, sorted (empty when fully overridden).
    public static func stillOwned(cue: String, owners: [String: String], attributes: Set<String>) -> [String] {
        var result: [String] = []
        
        for attribute in attributes {
            if let owner = owners[attribute], owner == cue {
                result.append(attribute)
            }
        }
        
        return result.sorted()
    }
}