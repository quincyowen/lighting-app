import Foundation

public struct TwoFingerChange: Equatable {
    public var scale: Double
    public var rotationDegrees: Double
    public var panX: Double
    public var panY: Double
    public init(scale: Double, rotationDegrees: Double, panX: Double, panY: Double) {
        self.scale = scale
        self.rotationDegrees = rotationDegrees
        self.panX = panX
        self.panY = panY
    }
}

public enum TwoFingerDelta {
    public static func change(a0: [Double], b0: [Double], a1: [Double], b1: [Double]) -> TwoFingerChange? {
        // Check if all points have exactly 2 coordinates
        guard a0.count == 2, b0.count == 2, a1.count == 2, b1.count == 2 else {
            return nil
        }
        
        // Calculate vectors
        let v0x = b0[0] - a0[0]
        let v0y = b0[1] - a0[1]
        let v1x = b1[0] - a1[0]
        let v1y = b1[1] - a1[1]
        
        // Calculate lengths
        let len0 = sqrt(v0x * v0x + v0y * v0y)
        let len1 = sqrt(v1x * v1x + v1y * v1y)
        
        // Return nil if any length is too small
        guard len0 >= 1e-9 && len1 >= 1e-9 else {
            return nil
        }
        
        // Calculate scale
        let scale = len1 / len0
        
        // Calculate rotation in radians, then convert to degrees
        let rotationRadians = atan2(v1y, v1x) - atan2(v0y, v0x)
        var rotationDegrees = rotationRadians * 180 / Double.pi
        
        // Wrap rotation into (-180, 180]
        if rotationDegrees > 180 {
            rotationDegrees -= 360
        } else if rotationDegrees <= -180 {
            rotationDegrees += 360
        }
        
        // Calculate pan
        let mid0x = (a0[0] + b0[0]) / 2
        let mid0y = (a0[1] + b0[1]) / 2
        let mid1x = (a1[0] + b1[0]) / 2
        let mid1y = (a1[1] + b1[1]) / 2
        
        let panX = mid1x - mid0x
        let panY = mid1y - mid0y
        
        return TwoFingerChange(scale: scale, rotationDegrees: rotationDegrees, panX: panX, panY: panY)
    }
}