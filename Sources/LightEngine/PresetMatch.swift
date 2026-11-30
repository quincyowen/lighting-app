import Foundation

public enum PresetMatch {
    /// Matching preset names, most attributes first, then by name.
    public static func matches(current: [String: Double], presets: [String: [String: Double]], tolerance: Double) -> [String] {
        let t = max(0, tolerance) + 1e-9
        var matchingPresets: [(name: String, count: Int)] = []
        
        for (presetName, presetValues) in presets {
            var matches = true
            var attributeCount = 0
            
            // Check if all attributes in the preset match current values within tolerance
            for (key, presetValue) in presetValues {
                if let currentValue = current[key] {
                    attributeCount += 1
                    if abs(currentValue - presetValue) > t {
                        matches = false
                        break
                    }
                } else {
                    matches = false
                    break
                }
            }
            
            // Only include presets that match all their attributes
            if matches && attributeCount > 0 {
                matchingPresets.append((name: presetName, count: attributeCount))
            }
        }
        
        // Sort by attribute count (descending) then by name (ascending)
        return matchingPresets.sorted { first, second in
            if first.count != second.count {
                return first.count > second.count
            }
            return first.name < second.name
        }.map { $0.name }
    }
    
    public static func best(current: [String: Double], presets: [String: [String: Double]], tolerance: Double) -> String? {
        return matches(current: current, presets: presets, tolerance: tolerance).first
    }
}