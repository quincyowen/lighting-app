import Foundation

public struct FaderDeadband {
    public let threshold: Double
    private var lastValue: Double?

    public init(threshold: Double = 0.01) {
        self.threshold = threshold
    }

    /// Returns the value to use, or nil to ignore this reading.
    public mutating func feed(_ value: Double) -> Double? {
        let clampedValue = max(0, min(1, value))
        if lastValue == nil {
            lastValue = clampedValue
            return clampedValue
        }
        if abs(clampedValue - lastValue!) >= threshold || clampedValue == 0 || clampedValue == 1 {
            lastValue = clampedValue
            return clampedValue
        }
        return nil
    }
}
