import Foundation

public enum TimecodeSeek {
    /// "start", "paused", "play" or "jump"
    public static func classify(previous: Double?, current: Double, elapsed: Double, tolerance: Double) -> String {
        // previous nil → "start".
        guard let previous = previous else {
            return "start"
        }
        
        // d = current - previous. d == 0 → "paused".
        let delta = current - previous
        if delta == 0 {
            return "paused"
        }
        
        // elapsed <= 0 → "jump".
        if elapsed <= 0 {
            return "jump"
        }
        
        // abs(d - elapsed) <= max(0, tolerance) → "play". Otherwise "jump" (this includes going backwards).
        let difference = abs(delta - elapsed)
        if difference <= max(0, tolerance) {
            return "play"
        } else {
            return "jump"
        }
    }
}