import Foundation

public enum InverseLerp {
    public static func fraction(_ value: Double, lo: Double, hi: Double) -> Double {
        if lo == hi {
            return 0
        }
        let f = (value - lo) / (hi - lo)
        return min(max(f, 0), 1)
    }
}
