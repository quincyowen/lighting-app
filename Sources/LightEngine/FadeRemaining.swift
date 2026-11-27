import Foundation

public enum FadeRemaining {
    public static func seconds(elapsed: Double, delay: Double, fade: Double) -> Double {
        max(0, max(0, delay) + max(0, fade) - elapsed)
    }
    
    public static func progress(elapsed: Double, delay: Double, fade: Double) -> Double {
        if elapsed < delay {
            return 0
        }
        if fade <= 0 {
            return 1
        }
        return min(1, (elapsed - delay) / fade)
    }
    
    public static func label(elapsed: Double, delay: Double, fade: Double) -> String {
        let s = seconds(elapsed: elapsed, delay: delay, fade: fade)
        if s <= 0 {
            return ""
        }
        return String(format: "%.1fs", s)
    }
}