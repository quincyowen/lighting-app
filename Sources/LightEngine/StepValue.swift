import Foundation

public enum StepValue {
    public static func step(_ value: Double, by delta: Double, min lo: Double, max hi: Double, wrap: Bool) -> Double {
        guard hi > lo else { return lo }
        let r = value + delta
        if !wrap { return min(hi, max(lo, r)) }
        let span = hi - lo
        let x = r - lo
        return lo + x - span * floor(x / span)
    }
}
