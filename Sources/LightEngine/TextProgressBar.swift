import Foundation

public enum TextProgressBar {
    public static func bar(_ fraction: Double, width: Int) -> String {
        if width <= 0 {
            return ""
        }
        
        let clampedFraction: Double
        if fraction.isNaN {
            clampedFraction = 0
        } else {
            clampedFraction = min(max(fraction, 0), 1)
        }
        let filled = Int((clampedFraction * Double(width)).rounded())
        let filledChars = String(repeating: "█", count: filled)
        let emptyChars = String(repeating: "░", count: width - filled)
        return filledChars + emptyChars
    }
}