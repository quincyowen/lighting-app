import Foundation

public enum IdentifyBlink {
    public static func level(time: Double, period: Double = 0.5, duty: Double = 0.5) -> Double {
        if period <= 0 {
            return 1
        }
        
        let d = max(0, min(1, duty))
        let x = time / period
        let p = x - floor(x)
        
        return p < d ? 1 : 0
    }
    
    public static func finished(elapsed: Double, duration: Double) -> Bool {
        return duration > 0 && elapsed >= duration
    }
}