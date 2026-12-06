import Foundation

public enum PanTiltRange {
    public static func scale(_ value: Double, low: Double, high: Double, invert: Bool) -> Double {
        let clampedValue = min(max(value, 0), 1)
        let v = invert ? 1 - clampedValue : clampedValue
        return low + (high - low) * v
    }
    
    public static func unscale(_ output: Double, low: Double, high: Double, invert: Bool) -> Double {
        if high == low {
            return 0
        }
        let clampedOutput = min(max(output, low), high)
        let t = (clampedOutput - low) / (high - low)
        return invert ? 1 - t : t
    }
}