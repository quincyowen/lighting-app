import Foundation

public enum DMXFrameInterval {
    public static func milliseconds(hz: Double) -> Double {
        let clampedHz = min(max(hz, 1), 44)
        return 1000 / clampedHz
    }
}
