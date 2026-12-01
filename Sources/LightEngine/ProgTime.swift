import Foundation

public enum ProgTime {
    public static func value(from: Double, to: Double, elapsed: Double, time: Double, snap: Bool, snapPercent: Double) -> Double {
        if time <= 0 || elapsed >= time {
            return to
        }
        if elapsed <= 0 {
            return from
        }
        
        let p = elapsed / time
        
        if snap {
            let clampedSnapPercent = max(0, min(1, snapPercent))
            return p >= clampedSnapPercent ? to : from
        } else {
            return from + (to - from) * p
        }
    }
    
    public static func done(elapsed: Double, time: Double) -> Bool {
        return time <= 0 || elapsed >= time
    }
}