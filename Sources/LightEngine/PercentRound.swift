import Foundation

public enum PercentRound {
    public static func percent(_ value: Double) -> Int {
        let v = min(max(value, 0), 1)
        return Int((v * 100).rounded())
    }
}
