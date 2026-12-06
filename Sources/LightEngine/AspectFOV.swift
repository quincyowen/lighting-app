import Foundation

public enum AspectFOV {
    public static func horizontal(fovYDegrees: Double, aspect: Double) -> Double? {
        guard fovYDegrees > 0 && fovYDegrees < 180 && aspect > 0 else {
            return nil
        }
        
        let fovYRadians = fovYDegrees * Double.pi / 180
        let halfFovYRadians = fovYRadians / 2
        let tangentHalfFovY = tan(halfFovYRadians)
        let horizontalFovRadians = 2 * atan(tangentHalfFovY * aspect)
        let horizontalFovDegrees = horizontalFovRadians * 180 / Double.pi
        
        return horizontalFovDegrees
    }
}
