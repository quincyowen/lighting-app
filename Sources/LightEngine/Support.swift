import Foundation

/// Recoverable failure from show loading, playback control, or network output.
public struct LightError: Error, CustomStringConvertible, Equatable {
    public var message: String

    public init(_ message: String) {
        self.message = message
    }

    public var description: String { message }
}

func clamp(_ value: Double, _ low: Double, _ high: Double) -> Double {
    min(high, max(low, value))
}

func clamp01(_ value: Double) -> Double {
    clamp(value, 0, 1)
}

func nearlyEqual(_ a: Double, _ b: Double, epsilon: Double = 0.000_001) -> Bool {
    abs(a - b) <= epsilon
}
