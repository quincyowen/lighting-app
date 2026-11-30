import Foundation

public struct Keyframe: Equatable {
    public var time: Double
    public var value: Double
    /// "step", "linear" or "smooth"; applies to the segment that starts at this key.
    public var mode: String
    public init(time: Double, value: Double, mode: String) {
        self.time = time
        self.value = value
        self.mode = mode
    }
}

public enum KeyframeTrack {
    public static func value(_ keys: [Keyframe], at t: Double) -> Double? {
        // Empty keys → nil
        guard !keys.isEmpty else {
            return nil
        }
        
        // Sort keys by time (stable sort)
        let sortedKeys = keys.sorted { $0.time < $1.time }
        
        // If t <= first time → first value
        if t <= sortedKeys[0].time {
            return sortedKeys[0].value
        }
        
        // If t >= last time → last value
        if t >= sortedKeys[sortedKeys.count - 1].time {
            return sortedKeys[sortedKeys.count - 1].value
        }
        
        // Find the first i with key[i].time <= t < key[i + 1].time
        for i in 0..<sortedKeys.count - 1 {
            let key = sortedKeys[i]
            let nextKey = sortedKeys[i + 1]
            
            if key.time <= t && t < nextKey.time {
                let f = (t - key.time) / (nextKey.time - key.time)
                
                switch key.mode {
                case "step":
                    return key.value
                case "smooth":
                    // Smoothstep interpolation: f = f * f * (3 - 2 * f)
                    let smoothF = f * f * (3 - 2 * f)
                    return key.value + (nextKey.value - key.value) * smoothF
                default: // linear
                    return key.value + (nextKey.value - key.value) * f
                }
            }
        }
        
        // This should not happen if the logic above is correct
        return nil
    }
}