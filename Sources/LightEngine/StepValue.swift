import Foundation

public enum StepValue {
    public static func step(_ value: Double, by delta: Double, min lo: Double, max hi: Double, wrap: Bool) -> Double {
        let clampedHi = max(lo, hi)
        let result = value + delta
        
        if !wrap {
            return min(max(lo, result), clampedHi)
        } else {
            let span = clampedHi - lo
            let x = result - lo
            return lo + x - span * floor(x / span)
        }
    }
}
