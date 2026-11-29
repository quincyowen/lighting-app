import Foundation

public enum PolarMath {
    public static func point(angle: Double, radius: Double, centerX: Double = 0.5, centerY: Double = 0.5) -> [Double] {
        let radians = angle * Double.pi / 180
        let x = centerX + radius * cos(radians)
        let y = centerY + radius * sin(radians)
        return [x, y]
    }
    
    public static func angle(fromX: Double, fromY: Double, toX: Double, toY: Double) -> Double {
        let dx = toX - fromX
        let dy = toY - fromY
        var radians = atan2(dy, dx)
        let degrees = radians * 180 / Double.pi
        if degrees < 0 {
            return degrees + 360
        }
        return degrees
    }
    
    public static func distance(fromX: Double, fromY: Double, toX: Double, toY: Double) -> Double {
        let dx = toX - fromX
        let dy = toY - fromY
        return sqrt(dx * dx + dy * dy)
    }
}
