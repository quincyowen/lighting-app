import Foundation

public enum Backoff {
    public static func delay(attempt: Int, base: Double, cap: Double) -> Double {
        let b = max(0, base)
        let c = max(0, cap)
        let delay = b * pow(2.0, Double(attempt - 1))
        return min(c, delay)
    }
}
