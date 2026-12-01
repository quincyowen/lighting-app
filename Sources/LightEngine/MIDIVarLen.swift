import Foundation

public enum MIDIVarLen {
    public static func encode(_ value: Int) -> [UInt8] {
        guard value >= 0 && value <= 0x0FFFFFFF else {
            return []
        }
        
        var bytes: [UInt8] = [UInt8(value & 0x7F)]
        var v = value >> 7
        
        while v > 0 {
            bytes.insert(UInt8((v & 0x7F) | 0x80), at: 0)
            v = v >> 7
        }
        
        return bytes
    }
}
