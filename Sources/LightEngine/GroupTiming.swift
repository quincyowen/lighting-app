import Foundation

public enum GroupTiming {
    /// timings: group → [delay, fade] in seconds.
    public static func progress(group: String, timings: [String: [Double]], elapsed: Double) -> Double {
        let groupTimings = timings[group] ?? []
        let delay = groupTimings.count > 0 ? groupTimings[0] : 0
        let fade = groupTimings.count > 1 ? groupTimings[1] : 0
        
        if elapsed < delay {
            return 0
        }
        
        if fade <= 0 {
            return 1
        }
        
        return min(1, (elapsed - delay) / fade)
    }
    
    public static func duration(_ timings: [String: [Double]]) -> Double {
        var maxDuration: Double = 0
        
        for (_, groupTimings) in timings {
            let delay = groupTimings.count > 0 ? groupTimings[0] : 0
            let fade = groupTimings.count > 1 ? groupTimings[1] : 0
            let total = delay + fade
            
            if total > maxDuration {
                maxDuration = total
            }
        }
        
        return maxDuration
    }
    
    public static func isDone(_ timings: [String: [Double]], elapsed: Double) -> Bool {
        return elapsed >= duration(timings)
    }
}