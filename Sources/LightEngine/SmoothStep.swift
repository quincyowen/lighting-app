import Foundation

public enum SmoothStep {
    public static func value(edge0: Double, edge1: Double, x: Double) -> Double {
        if edge0 == edge1 {
            return x < edge0 ? 0 : 1
        } else {
            let t = (x - edge0) / (edge1 - edge0)
            let clampedT = min(max(t, 0), 1)
            return clampedT * clampedT * (3 - 2 * clampedT)
        }
    }
}
