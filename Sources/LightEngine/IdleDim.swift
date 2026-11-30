import Foundation

public enum IdleDim {
    /// Multiplier for intensities: 1 when active, standby once fully idle.
    public static func factor(now: Double, lastActivity: Double, after: Double, fade: Double, standby: Double) -> Double {
        let s = clamp(standby, 0...1)
        let t = now - lastActivity
        
        if t <= after {
            return 1
        }
        
        if fade <= 0 {
            return s
        }
        
        if t >= after + fade {
            return s
        }
        
        return 1 + (s - 1) * (t - after) / fade
    }
    
    private static func clamp(_ value: Double, _ range: ClosedRange<Double>) -> Double {
        return max(range.lowerBound, min(range.upperBound, value))
    }
}