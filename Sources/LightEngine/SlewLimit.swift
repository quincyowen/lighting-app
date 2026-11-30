import Foundation

public enum SlewLimit {
    public static func step(current: Double, target: Double, maxPerSecond: Double, dt: Double) -> Double {
        if maxPerSecond <= 0 {
            return target
        }
        
        let limit = maxPerSecond * max(0, dt)
        let delta = target - current
        let clampedDelta = min(max(delta, -limit), limit)
        return current + clampedDelta
    }
    
    public static func stepAll(current: [String: Double], target: [String: Double], maxPerSecond: Double, dt: Double) -> [String: Double] {
        var result: [String: Double] = [:]
        
        for (key, targetValue) in target {
            if let currentValue = current[key] {
                result[key] = step(current: currentValue, target: targetValue, maxPerSecond: maxPerSecond, dt: dt)
            } else {
                result[key] = targetValue
            }
        }
        
        return result
    }
    
    public static func timeToReach(current: Double, target: Double, maxPerSecond: Double) -> Double {
        if maxPerSecond <= 0 {
            return 0
        }
        return abs(target - current) / maxPerSecond
    }
}