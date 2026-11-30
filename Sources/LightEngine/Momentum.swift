import Foundation

public enum Momentum {
    public static func velocity(initial v0: Double, decay k: Double, after t: Double) -> Double {
        let t = max(0, t)
        if k <= 0 {
            return v0
        }
        return v0 * exp(-k * t)
    }
    
    public static func distance(initial v0: Double, decay k: Double, after t: Double) -> Double {
        let t = max(0, t)
        if k <= 0 {
            return v0 * t
        }
        return v0 / k * (1 - exp(-k * t))
    }
    
    /// Seconds until abs(velocity) falls to minSpeed. 0 when it already is; nil when it never does (k <= 0).
    public static func stopTime(initial v0: Double, decay k: Double, minSpeed: Double = 1) -> Double? {
        if abs(v0) <= minSpeed {
            return 0
        }
        if k <= 0 || minSpeed <= 0 {
            return nil
        }
        return log(abs(v0) / minSpeed) / k
    }
}