import Foundation

public enum RelativeEncoder {
    public static func delta(value: Int, mode: String) -> Int {
        // Return 0 if value is outside the valid range
        guard value >= 0 && value <= 127 else {
            return 0
        }
        
        switch mode {
        case "twos":
            if value == 0 || value == 64 {
                return 0
            } else if value >= 1 && value <= 63 {
                return value
            } else {
                // value >= 65 && value <= 127
                return value - 128
            }
        case "offset":
            return value - 64
        case "signbit":
            let magnitude = value & 0x3F
            if value & 0x40 != 0 {
                return -magnitude
            } else {
                return magnitude
            }
        default:
            return 0
        }
    }
}