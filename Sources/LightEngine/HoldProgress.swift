import Foundation

public enum HoldProgress {
    public static func progress(pressedAt: Double?, now: Double, hold: Double) -> Double {
        guard let pressedAt = pressedAt else { return 0 }
        let progress = (now - pressedAt) / hold
        return max(0, min(1, progress))
    }
    
    public static func fired(pressedAt: Double?, now: Double, hold: Double) -> Bool {
        return pressedAt != nil && progress(pressedAt: pressedAt, now: now, hold: hold) >= 1
    }
}
