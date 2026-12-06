import Foundation

public enum ThrowGeometry {
    public static func distance(height: Double, horizontal: Double) -> Double {
        return sqrt(height * height + horizontal * horizontal)
    }
    
    public static func tiltDegrees(height: Double, horizontal: Double) -> Double {
        if height == 0 && horizontal == 0 {
            return 0
        }
        return atan2(abs(horizontal), height) * 180 / .pi
    }
    
    public static func spotDiameter(distance: Double, beamAngleDegrees: Double) -> Double {
        if distance <= 0 || beamAngleDegrees <= 0 {
            return 0
        }
        let angleInRadians = (beamAngleDegrees / 2) * Double.pi / 180
        return 2 * distance * tan(angleInRadians)
    }
}
