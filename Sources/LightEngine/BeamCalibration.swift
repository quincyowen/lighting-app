import Foundation

public enum BeamCalibration {
    /// fixture [x, y, z] (z = height above floor), target and measured [x, y] on the floor.
    /// Returns [panOffsetDegrees, tiltOffsetDegrees], or nil for bad input.
    public static func offsets(fixture: [Double], target: [Double], measured: [Double]) -> [Double]? {
        // Check input validity
        guard fixture.count >= 3 else { return nil }
        guard target.count >= 2 else { return nil }
        guard measured.count >= 2 else { return nil }
        guard fixture[2] > 0 else { return nil }
        
        let fx = fixture[0]
        let fy = fixture[1]
        let fz = fixture[2]
        
        // Calculate dx and dy for target and measured points
        let targetDx = target[0] - fx
        let targetDy = target[1] - fy
        let measuredDx = measured[0] - fx
        let measuredDy = measured[1] - fy
        
        // Calculate pan angles in degrees
        let targetPan = atan2(targetDy, targetDx).toDegrees()
        let measuredPan = atan2(measuredDy, measuredDx).toDegrees()
        
        // Calculate tilt angles in degrees
        let targetTilt = atan2(sqrt(targetDx * targetDx + targetDy * targetDy), fz).toDegrees()
        let measuredTilt = atan2(sqrt(measuredDx * measuredDx + measuredDy * measuredDy), fz).toDegrees()
        
        // Calculate offsets
        var panOffset = targetPan - measuredPan
        // Wrap pan offset into -180..<180 range
        panOffset = panOffset - 360 * floor((panOffset + 180) / 360)
        
        let tiltOffset = targetTilt - measuredTilt
        
        // Round to 3 decimal places
        return [(panOffset * 1000).rounded() / 1000, (tiltOffset * 1000).rounded() / 1000]
    }
}

// Extension to convert radians to degrees
extension Double {
    func toDegrees() -> Double {
        return self * 180 / .pi
    }
}