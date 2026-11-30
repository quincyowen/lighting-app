import Foundation

public enum LampHours {
    /// times in seconds (ascending), levels 0...1, same length.
    public static func hours(times: [Double], levels: [Double], threshold: Double) -> Double {
        let n = min(times.count, levels.count)
        if n < 2 {
            return 0
        }
        
        var totalHours = 0.0
        for i in 0..<(n - 1) {
            if levels[i] > threshold {
                let duration = max(0, times[i + 1] - times[i])
                totalHours += duration / 3600
            }
        }
        
        return totalHours
    }
    
    public static func untilService(total: Double, every: Double) -> Double {
        if every <= 0 {
            return 0
        }
        
        let r = total - every * floor(total / every)
        return every - r
    }
}