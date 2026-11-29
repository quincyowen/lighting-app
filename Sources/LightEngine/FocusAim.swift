import Foundation

public enum FocusAim {
    /// fixture and target are [x, y, z] in the same units (x = stage left→right, y = upstage→downstage, z = up).
    /// Pan 0 faces +y (downstage), +90 faces +x. Tilt 0 points straight down for a hanging fixture (straight up for a standing one).
    public static func angles(fixture: [Double], target: [Double], hanging: Bool = true) -> (pan: Double, tilt: Double)?
    {
        // Check if both arrays have at least 3 values
        guard fixture.count >= 3 && target.count >= 3 else {
            return nil
        }
        
        // Calculate differences
        let dx = target[0] - fixture[0]
        let dy = target[1] - fixture[1]
        let dz = target[2] - fixture[2]
        
        // If all differences are zero, return nil
        if dx == 0 && dy == 0 && dz == 0 {
            return nil
        }
        
        // Calculate pan angle using atan2
        var pan = atan2(dx, dy).degrees
        
        // If horizontal distance is zero, set pan to 0
        let horizontal = sqrt(dx * dx + dy * dy)
        if horizontal == 0 {
            pan = 0
        }
        
        // Calculate tilt angle using atan2
        let tilt = atan2(horizontal, hanging ? -dz : dz).degrees
        
        return (pan: pan, tilt: tilt)
    }
    
    /// Map angles to 0...1 with 0.5 = centre of the range.
    public static func dmx(pan: Double, tilt: Double, panRange: Double = 540, tiltRange: Double = 270) -> (pan: Double, tilt: Double)
    {
        // Calculate pan fraction
        let panFraction: Double
        if panRange <= 0 {
            panFraction = 0.5
        } else {
            panFraction = 0.5 + pan / panRange
        }
        
        // Calculate tilt fraction
        let tiltFraction: Double
        if tiltRange <= 0 {
            tiltFraction = 0.5
        } else {
            tiltFraction = 0.5 + tilt / tiltRange
        }
        
        // Clamp values to 0...1 range using custom clamping function
        let clampedPan = clampValue(panFraction)
        let clampedTilt = clampValue(tiltFraction)
        
        return (pan: clampedPan, tilt: clampedTilt)
    }
}

// Extension to convert radians to degrees
extension Double {
    var degrees: Double {
        return self * 180 / .pi
    }
}

// Custom clamping function to avoid conflicts with existing code
func clampValue(_ value: Double) -> Double {
    return max(0, min(1, value))
}