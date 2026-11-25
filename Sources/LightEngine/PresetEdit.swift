import Foundation

public struct PresetEdit {
    /// Updates a preset with values from the programmer.
    /// - Parameters:
    ///   - preset: The preset to update
    ///   - programmer: Current programmer values for fixtures and attributes
    /// - Returns: A new preset with updated values
    public static func updated(preset: Preset, programmer: [String: [String: Double]]) -> Preset {
        var updatedPreset = preset
        
        // Update fixture values from programmer
        for (fixtureID, attributes) in programmer {
            if updatedPreset.fixtureValues[fixtureID] == nil {
                updatedPreset.fixtureValues[fixtureID] = [:]
            }
            
            for (attribute, value) in attributes {
                let cell = CueCell(value: value)
                updatedPreset.fixtureValues[fixtureID]?[attribute] = cell
            }
        }
        
        // Remove any fixture values that are no longer in the programmer (they should be kept as-is if not present)
        // This is a bit tricky since we want to keep existing values for fixtures not in programmer
        
        return updatedPreset
    }
}