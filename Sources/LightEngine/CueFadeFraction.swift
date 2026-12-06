import Foundation

public enum CueFadeFraction {
    public static func fraction(elapsed: Double, delay: Double, fade: Double) -> Double {
        let delay = max(delay, 0)
        let fade = max(fade, 0)
        
        if elapsed < delay {
            return 0
        } else if fade == 0 {
            return 1
        } else {
            return min(max((elapsed - delay) / fade, 0), 1)
        }
    }
    
    public static func remaining(elapsed: Double, delay: Double, fade: Double) -> Double {
        let delay = max(delay, 0)
        let fade = max(fade, 0)
        
        return max(delay + fade - elapsed, 0)
    }
}
