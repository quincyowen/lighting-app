import Foundation

public enum PitchBendFader {
    public static func encode(level: Double, fader: Int) -> [UInt8]? {
        guard fader >= 0 && fader <= 8 else {
            return nil
        }
        
        let clampedLevel = max(0, min(1, level))
        let v = Int((clampedLevel * 16383).rounded())
        let faderByte = 0xE0 | fader
        let byte1 = v & 0x7F
        let byte2 = v >> 7
        
        return [UInt8(faderByte), UInt8(byte1), UInt8(byte2)]
    }
    
    /// [fader, level]
    public static func decode(_ bytes: [UInt8]) -> [Double]? {
        guard bytes.count == 3 else {
            return nil
        }
        
        let statusByte = bytes[0]
        guard (statusByte & 0xF0) == 0xE0 else {
            return nil
        }
        
        let fader = statusByte & 0x0F
        guard fader <= 8 else {
            return nil
        }
        
        let byte1 = Int(bytes[1])
        let byte2 = Int(bytes[2])
        
        guard byte1 < 0x80 && byte2 < 0x80 else {
            return nil
        }
        
        let v = byte1 | (byte2 << 7)
        let level = Double(v) / 16383
        
        return [Double(fader), level]
    }
    
    public static func touch(note: Int) -> Int? {
        guard note >= 104 && note <= 112 else {
            return nil
        }
        
        return note - 104
    }
}

// Test the exact case that's failing
let result = PitchBendFader.decode([0xE3, 0x00, 0x40])
print("Result: \(String(describing: result))")