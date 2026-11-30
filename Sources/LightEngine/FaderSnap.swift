import Foundation

public enum FaderSnap {
    /// Non-fadeable property under a cue fader: below 0.5 the base value, at 0.5 or above the cue value.
    public static func snapped<T>(base: T, cue: T, level: Double) -> T {
        if level < 0.5 {
            return base
        } else {
            return cue
        }
    }
    
    /// Fadeable property: base + (cue - base) * level, with level clamped to 0...1.
    public static func faded(base: Double, cue: Double, level: Double) -> Double {
        let l = min(1, max(0, level))
        return base + (cue - base) * l
    }
    
    /// true when moving the fader from one level to another crosses the 50% flip point.
    public static func crossesSnap(from: Double, to: Double) -> Bool {
        (from < 0.5) != (to < 0.5)
    }
}