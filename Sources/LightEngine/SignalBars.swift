import Foundation

public enum SignalBars {
    public static func bars(percent: Int) -> Int {
        let clampedPercent = max(0, min(100, percent))
        if clampedPercent <= 25 {
            return 1
        } else if clampedPercent <= 50 {
            return 2
        } else if clampedPercent <= 75 {
            return 3
        } else {
            return 4
        }
    }

    public static func glyph(bars: Int) -> String {
        let clampedBars = max(0, min(4, bars))
        let filledBars = String(repeating: "▮", count: clampedBars)
        let emptyBars = String(repeating: "▯", count: 4 - clampedBars)
        return filledBars + emptyBars
    }
}
