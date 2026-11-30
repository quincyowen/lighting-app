import Foundation

public enum CubicBezierEase {
    public static func value(t: Double, x1: Double, y1: Double, x2: Double, y2: Double) -> Double {
        // Clamp t, x1 and x2 to 0...1
        let tClamped = max(0, min(1, t))
        let x1Clamped = max(0, min(1, x1))
        let x2Clamped = max(0, min(1, x2))
        
        // Handle edge cases
        if tClamped == 0 { return 0 }
        if tClamped == 1 { return 1 }
        
        // Find s using bisection method
        var lo = 0.0
        var hi = 1.0
        
        for _ in 0..<60 {
            let mid = (lo + hi) / 2
            // Calculate bx(s) - the x-coordinate of the bezier curve at parameter s
            let bx = 3 * (1 - mid) * (1 - mid) * mid * x1Clamped + 3 * (1 - mid) * mid * mid * x2Clamped + mid * mid * mid
            
            if bx < tClamped {
                lo = mid
            } else {
                hi = mid
            }
        }
        
        let s = (lo + hi) / 2
        
        // Calculate by(s) - the y-coordinate of the bezier curve at parameter s
        let by = 3 * (1 - s) * (1 - s) * s * y1 + 3 * (1 - s) * s * s * y2 + s * s * s
        
        return by
    }
    
    /// [x1, y1, x2, y2] for "linear", "ease", "ease-in", "ease-out", "ease-in-out"; nil otherwise.
    public static func preset(_ name: String) -> [Double]? {
        switch name {
        case "linear":
            return [0, 0, 1, 1]
        case "ease":
            return [0.25, 0.1, 0.25, 1]
        case "ease-in":
            return [0.42, 0, 1, 1]
        case "ease-out":
            return [0, 0, 0.58, 1]
        case "ease-in-out":
            return [0.42, 0, 0.58, 1]
        default:
            return nil
        }
    }
}