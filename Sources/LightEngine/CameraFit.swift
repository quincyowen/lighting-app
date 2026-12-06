import Foundation

public enum CameraFit {
    public static func distance(width: Double, fovDegrees: Double, margin: Double) -> Double {
        if width <= 0 || fovDegrees <= 0 || fovDegrees >= 180 {
            return 0
        }
        let w = width * (1 + max(margin, 0))
        let fovRadians = fovDegrees * Double.pi / 180
        return (w / 2) / tan(fovRadians / 2)
    }
    
    public static func visibleWidth(distance: Double, fovDegrees: Double) -> Double {
        if distance <= 0 || fovDegrees <= 0 || fovDegrees >= 180 {
            return 0
        }
        let fovRadians = fovDegrees * Double.pi / 180
        return 2 * distance * tan(fovRadians / 2)
    }
}
