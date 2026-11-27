import Foundation

public enum Countdown {
    public static func remaining(target: Double, now: Double) -> Double {
        max(0, target - now)
    }
    
    public static func label(seconds: Double) -> String {
        let s = Int(max(0, seconds).rounded(.up))
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        
        if h > 0 {
            return "\(h):\(String(format: "%02d", m)):\(String(format: "%02d", sec))"
        } else {
            return "\(m):\(String(format: "%02d", sec))"
        }
    }
    
    public static func stopwatchLabel(elapsed: Double) -> String {
        let s = Int(max(0, elapsed).rounded(.down))
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        
        if h > 0 {
            return "\(h):\(String(format: "%02d", m)):\(String(format: "%02d", sec))"
        } else {
            return "\(m):\(String(format: "%02d", sec))"
        }
    }
    
    public static func didHitZero(previousNow: Double, now: Double, target: Double) -> Bool {
        previousNow < target && now >= target
    }
}