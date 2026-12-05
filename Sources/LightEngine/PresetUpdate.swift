import Foundation

public enum PresetUpdate {
    /// The preset after writing `programmer` (fixture id -> attribute -> 0...1 value) with `mode`.
    public static func apply(_ preset: Preset, programmer: [String: [String: Double]], mode: StoreMode) -> Preset {
        var result = preset
        
        // Check if programmer is empty
        let isEmpty = programmer.values.allSatisfy { $0.isEmpty }
        if isEmpty {
            return result
        }
        
        switch mode {
        case .store:
            result.groupValues = [:]
            result.fixtureValues = [:]
            
            for (fixtureId, attributes) in programmer {
                if !attributes.isEmpty {
                    result.fixtureValues[fixtureId] = [:]
                    for (attribute, value) in attributes {
                        let clampedValue = min(max(value, 0), 1)
                        result.fixtureValues[fixtureId]?[attribute] = CueCell(value: clampedValue)
                    }
                }
            }
            
        case .update:
            for (fixtureId, attributes) in programmer {
                if !attributes.isEmpty {
                    if result.fixtureValues[fixtureId] == nil {
                        result.fixtureValues[fixtureId] = [:]
                    }
                    
                    for (attribute, value) in attributes {
                        let clampedValue = min(max(value, 0), 1)
                        result.fixtureValues[fixtureId]?[attribute] = CueCell(value: clampedValue)
                    }
                }
            }
            
        case .merge:
            for (fixtureId, attributes) in programmer {
                if !attributes.isEmpty {
                    if result.fixtureValues[fixtureId] == nil {
                        result.fixtureValues[fixtureId] = [:]
                    }
                    
                    for (attribute, value) in attributes {
                        if result.fixtureValues[fixtureId]?[attribute] == nil {
                            let clampedValue = min(max(value, 0), 1)
                            result.fixtureValues[fixtureId]?[attribute] = CueCell(value: clampedValue)
                        }
                    }
                }
            }
        }
        
        return result
    }
    
    /// The show with that preset updated. Throws LightError("The programmer is empty") when `programmer` holds no values,
    /// and LightError("Unknown preset \(id)") when no preset has that id.
    public static func update(show: Show, presetID id: String, programmer: [String: [String: Double]], mode: StoreMode) throws -> Show {
        // Check if programmer is empty
        let isEmpty = programmer.values.allSatisfy { $0.isEmpty }
        if isEmpty {
            throw LightError("The programmer is empty")
        }
        
        // Find preset index
        guard let index = show.presets.firstIndex(where: { $0.id == id }) else {
            throw LightError("Unknown preset \(id)")
        }
        
        // Update preset
        let updatedPreset = apply(show.presets[index], programmer: programmer, mode: mode)
        var updatedShow = show
        updatedShow.presets[index] = updatedPreset
        
        return updatedShow
    }
}