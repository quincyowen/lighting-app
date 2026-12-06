import Foundation

public enum AngleWrap {
    public static func wrap180(_ degrees: Double) -> Double {
        var x = degrees.truncatingRemainder(dividingBy: 360)
        if x > 180 {
            x -= 360
        }
        if x <= -180 {
            x += 360
        }
        return x
    }
    
    public static func wrap360(_ degrees: Double) -> Double {
        var x = degrees.truncatingRemainder(dividingBy: 360)
        if x < 0 {
            x += 360
        }
        return x
    }
    
    public static func delta(from: Double, to: Double) -> Double {
        return wrap180(to - from)
    }
}