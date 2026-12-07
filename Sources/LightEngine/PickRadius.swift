import Foundation

public enum PickRadius {
    public static func worldRadius(pixels: Double, depth: Double, fovYDegrees: Double, viewHeight: Double) -> Double {
        // Check for invalid inputs
        guard pixels.isFinite && depth > 0 && viewHeight > 0 && fovYDegrees > 0 && fovYDegrees < 180 && depth.isFinite else {
            return 0
        }
        
        let fovYRadians = fovYDegrees * .pi / 180
        let worldPerPixel = 2 * depth * tan(fovYRadians / 2) / viewHeight
        return pixels * worldPerPixel
    }
    
    public static func pixelRadius(world: Double, depth: Double, fovYDegrees: Double, viewHeight: Double) -> Double {
        // Check for invalid inputs
        guard world.isFinite && depth > 0 && viewHeight > 0 && fovYDegrees > 0 && fovYDegrees < 180 && depth.isFinite else {
            return 0
        }
        
        let fovYRadians = fovYDegrees * .pi / 180
        let worldPerPixel = 2 * depth * tan(fovYRadians / 2) / viewHeight
        return world / worldPerPixel
    }
}