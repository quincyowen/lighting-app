import Foundation

public enum PadColorVelocity {
    /// APC mini velocities: 0 off, 1 green, 2 green blink, 3 red, 4 red blink, 5 yellow, 6 yellow blink.
    public static func velocity(red: Double, green: Double, blue: Double, blink: Bool) -> Int {
        // Clamp values to 0...1
        let clampedRed = max(0, min(1, red))
        let clampedGreen = max(0, min(1, green))
        let clampedBlue = max(0, min(1, blue))
        
        // Find maximum value
        let m = max(clampedRed, clampedGreen, clampedBlue)
        
        // If max is less than 0.1, return 0 (off)
        if m < 0.1 {
            return 0
        }
        
        // Determine base color
        let base: Int
        if clampedRed >= 0.5 * m && clampedGreen >= 0.5 * m {
            // Yellow
            base = 5
        } else if clampedRed > clampedGreen {
            // Red
            base = 3
        } else {
            // Green
            base = 1
        }
        
        // Add blink offset if blinking
        return base + (blink ? 1 : 0)
    }
    
    public static func name(_ velocity: Int) -> String {
        switch velocity {
        case 0: return "off"
        case 1: return "green"
        case 2: return "green blink"
        case 3: return "red"
        case 4: return "red blink"
        case 5: return "yellow"
        case 6: return "yellow blink"
        default: return "unknown"
        }
    }
}