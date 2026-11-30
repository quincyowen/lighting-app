import Foundation

public enum KeyRepeat {
    /// Repeats fired after holding a key for `held` seconds: none before delay, one at delay, then one every interval.
    public static func count(held: Double, delay: Double = 0.5, interval: Double = 0.1) -> Int {
        if held < delay {
            return 0
        }
        if interval <= 0 {
            return 1
        }
        return 1 + Int(((held - delay) / interval + 1e-9).rounded(.down))
    }
    
    public static func step(shift: Bool, option: Bool, normal: Double = 1, coarse: Double = 10, fine: Double = 0.1) -> Double {
        if option {
            return fine
        } else if shift {
            return coarse
        } else {
            return normal
        }
    }
}