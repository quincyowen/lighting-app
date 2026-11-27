import Foundation

public enum BlindDiff {
    public static func changes(live: [String: [String: Double]], blind: [String: [String: Double]], tolerance: Double) -> [String] {
        var result: [String] = []
        
        // Get all fixture IDs from both dictionaries
        let allFixtureIds = Set(live.keys).union(blind.keys)
        
        for fixtureId in allFixtureIds {
            let liveAttributes = live[fixtureId] ?? [:]
            let blindAttributes = blind[fixtureId] ?? [:]
            
            // Get all attribute names from both dictionaries
            let allAttributeNames = Set(liveAttributes.keys).union(blindAttributes.keys)
            
            for attributeName in allAttributeNames {
                let liveValue = liveAttributes[attributeName] ?? 0
                let blindValue = blindAttributes[attributeName] ?? 0
                
                if abs(blindValue - liveValue) > tolerance {
                    result.append("\(fixtureId).\(attributeName)")
                }
            }
        }
        
        // Sort the result ascending
        return result.sorted()
    }
}