import Foundation

public enum TrackingOps {
    /// cues[i] holds only the values stored in cue i (tracking).
    public static func state(_ cues: [[String: Double]], at index: Int) -> [String: Double] {
        // If index is outside the array bounds, return empty dictionary
        guard index >= 0 && index < cues.count else {
            return [:]
        }
        
        // Merge cues[0...index] in order; later values overwrite earlier ones
        var result: [String: Double] = [:]
        for i in 0...index {
            for (key, value) in cues[i] {
                result[key] = value
            }
        }
        
        return result
    }
    
    public static func blocked(_ cues: [[String: Double]], at index: Int) -> [[String: Double]] {
        // If index is outside the array bounds, return cues unchanged
        guard index >= 0 && index < cues.count else {
            return cues
        }
        
        // Create a copy of cues
        var result = cues
        
        // Set cues[index] to the state at that index
        result[index] = state(cues, at: index)
        
        return result
    }
    
    public static func unblocked(_ cues: [[String: Double]], at index: Int) -> [[String: Double]] {
        // If index is outside the array bounds, return cues unchanged
        guard index >= 0 && index < cues.count else {
            return cues
        }
        
        // If index is 0, return cues unchanged
        if index == 0 {
            return cues
        }
        
        // Get the previous state
        let prev = state(cues, at: index - 1)
        
        // Create a copy of cues
        var result = cues
        
        // Filter cues[index] to keep only keys whose value is not in prev or differs from prev by more than 1e-9
        var filtered: [String: Double] = [:]
        for (key, value) in cues[index] {
            if let prevValue = prev[key] {
                // Check if values differ by more than 1e-9
                if abs(value - prevValue) > 1e-9 {
                    filtered[key] = value
                }
            } else {
                // Key doesn't exist in previous state, so include it
                filtered[key] = value
            }
        }
        
        result[index] = filtered
        
        return result
    }
}