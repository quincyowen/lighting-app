import Foundation

public enum SignalBars {
    public static func bars(percent: Int) -> Int {
        let p = min(100, max(0, percent))
        if p == 0 { return 0 }
        if p <= 25 { return 1 }
        if p <= 50 { return 2 }
        return p <= 75 ? 3 : 4
    }
    public static func glyph(bars: Int) -> String {
        let b = min(4, max(0, bars))
        return String(repeating: "▮", count: b) + String(repeating: "▯", count: 4 - b)
    }
}
