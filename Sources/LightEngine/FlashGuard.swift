import Foundation

public enum FlashGuard {
    public static func isSafe(_ flashTimes: [Double], maxPerSecond: Int) -> Bool {
        return firstViolation(flashTimes, maxPerSecond: maxPerSecond) == nil
    }
    
    /// Start time of the first window that has too many flashes.
    public static func firstViolation(_ flashTimes: [Double], maxPerSecond: Int) -> Double? {
        let sortedTimes = flashTimes.sorted()
        let maxPerSecond = max(0, maxPerSecond)
        
        for time in sortedTimes {
            let windowEnd = time + 1.0
            var count = 0
            
            for flashTime in sortedTimes {
                if flashTime >= time && flashTime < windowEnd {
                    count += 1
                }
            }
            
            if count > maxPerSecond {
                return time
            }
        }
        
        return nil
    }
    
    public static func safeRate(_ hz: Double, maxPerSecond: Int) -> Double {
        let maxPerSecond = max(0, maxPerSecond)
        return min(max(0, hz), Double(maxPerSecond))
    }
}