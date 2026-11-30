import Foundation

public enum DMXInvert {
    public static func invert8(_ value: Int) -> Int {
        let clamped = max(0, min(255, value))
        return 255 - clamped
    }
    
    /// [coarse, fine]
    public static func invert16(coarse: Int, fine: Int) -> [Int] {
        let coarseClamped = max(0, min(255, coarse))
        let fineClamped = max(0, min(255, fine))
        let value = coarseClamped * 256 + fineClamped
        let inverted = 65535 - value
        return [inverted >> 8, inverted & 0xFF]
    }
    
    /// channels are 1-based.
    public static func apply(_ frame: [Int], channels: Set<Int>) -> [Int] {
        var result = frame
        for channel in channels {
            if channel >= 1 && channel <= result.count {
                result[channel - 1] = invert8(result[channel - 1])
            }
        }
        return result
    }
}