import Foundation

public enum RotationSnap {
    public static func normalized(_ degrees: Double) -> Double {
        var a = (degrees + 180).truncatingRemainder(dividingBy: 360)
        if a < 0 {
            a += 360
        }
        return a - 180
    }
    
    public static func snapped(_ degrees: Double, step: Double = 15) -> Double {
        let result: Double
        if step > 0 {
            result = (degrees / step).rounded() * step
        } else {
            result = degrees
        }
        return normalized(result)
    }
    
    /// Angle from the centre to a point on screen (y grows downward): 0 = straight up, clockwise positive.
    public static func angle(centerX: Double, centerY: Double, x: Double, y: Double) -> Double {
        let dx = x - centerX
        let dy = y - centerY
        let radians = atan2(dx, -dy)
        let degrees = radians * 180 / Double.pi
        return normalized(degrees)
    }
}