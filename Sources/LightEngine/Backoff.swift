import Foundation

public enum Backoff {
    public static func delay(attempt: Int, base: Double, cap: Double) -> Double {
        guard attempt > 0 else { return 0 }
        let b = max(0, base)
        let c = max(0, cap)
        return min(c, b * pow(2.0, Double(attempt - 1)))
    }
}
