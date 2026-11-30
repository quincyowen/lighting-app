import Foundation

public enum Preheat {
    public static func output(level: Double, preheat: Double, enabled: Bool) -> Double {
        let clampedLevel = max(0, min(level, 1))
        let clampedPreheat = max(0, min(preheat, 1))
        
        if enabled {
            return max(clampedLevel, clampedPreheat)
        } else {
            return clampedLevel
        }
    }
}
