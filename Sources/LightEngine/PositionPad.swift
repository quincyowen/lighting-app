import Foundation

public enum PositionPad {
    /// Pad point (x right, y down, both 0...1) → [pan, tilt] in 0...1.
    public static func panTilt(x: Double, y: Double, invertX: Bool, invertY: Bool, swap: Bool) -> [Double] {
        // Clamp inputs to 0...1
        let clampedX = max(0, min(1, x))
        let clampedY = max(0, min(1, y))
        
        // Apply inversion
        let sx = invertX ? 1 - clampedX : clampedX
        let sy = invertY ? clampedY : 1 - clampedY
        
        // Apply swap if needed
        if swap {
            return [sy, sx]
        } else {
            return [sx, sy]
        }
    }
    
    /// Exact inverse of panTilt → [x, y].
    public static func point(pan: Double, tilt: Double, invertX: Bool, invertY: Bool, swap: Bool) -> [Double] {
        // Clamp inputs to 0...1
        let clampedPan = max(0, min(1, pan))
        let clampedTilt = max(0, min(1, tilt))
        
        // Apply swap if needed
        let sx: Double
        let sy: Double
        if swap {
            sx = clampedTilt
            sy = clampedPan
        } else {
            sx = clampedPan
            sy = clampedTilt
        }
        
        // Apply inversion
        let x = invertX ? 1 - sx : sx
        let y = invertY ? sy : 1 - sy
        
        return [x, y]
    }
}