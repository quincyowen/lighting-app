import Foundation

public enum RateMaster {
    /// Time multiplier for a fader position 0...1: 0 → 4, 0.5 → 1, 1 → 0.25.
    public static func multiplier(fader: Double) -> Double {
        let f = max(0, min(1, fader))
        return pow(4.0, (0.5 - f) * 2)
    }
    
    public static func scaled(seconds: Double, fader: Double) -> Double {
        max(0, seconds) * multiplier(fader: fader)
    }
    
    public static func fader(forMultiplier m: Double) -> Double {
        if m <= 0 {
            return 1
        } else {
            let f = 0.5 - (log(m) / log(4.0)) / 2
            return max(0, min(1, f))
        }
    }
}