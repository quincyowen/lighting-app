import Foundation

public enum OSCTimetag {
    public static let immediate: UInt64 = 1
    
    public static func fromUnix(_ seconds: Double) -> UInt64 {
        var s = seconds + 2208988800 // seconds from 1900 to 1970
        if s < 0 {
            return immediate
        }
        
        let whole = Int(floor(s))
        let fraction = UInt64(((s - Double(whole)) * 4294967296).rounded())
        
        var result = UInt64(whole) << 32 | fraction
        
        // Handle overflow of fraction
        if fraction == 4294967296 {
            result = UInt64(whole + 1) << 32 | 0
        }
        
        return result
    }
    
    /// nil for the "immediately" timetag.
    public static func toUnix(_ tag: UInt64) -> Double? {
        if tag == immediate {
            return nil
        }
        return Double(tag >> 32) - 2208988800 + Double(tag & 0xFFFFFFFF) / 4294967296
    }
    
    public static func bytes(_ tag: UInt64) -> [UInt8] {
        return [
            UInt8((tag >> 56) & 0xFF),
            UInt8((tag >> 48) & 0xFF),
            UInt8((tag >> 40) & 0xFF),
            UInt8((tag >> 32) & 0xFF),
            UInt8((tag >> 24) & 0xFF),
            UInt8((tag >> 16) & 0xFF),
            UInt8((tag >> 8) & 0xFF),
            UInt8(tag & 0xFF)
        ]
    }
}