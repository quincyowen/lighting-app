import Foundation

public enum LTCFrame {
    /// bits: 80 values (0 or 1) in transmission order. Returns [hours, minutes, seconds, frames, dropFrame] or nil.
    public static func decode(_ bits: [UInt8]) -> [Int]? {
        // Check if we have exactly 80 bits
        guard bits.count == 80 else { return nil }
        
        // Check that all bits are either 0 or 1
        for bit in bits {
            if bit != 0 && bit != 1 { return nil }
        }
        
        // Check sync word (bits 64...79)
        let syncWord = [UInt8](bits[64..<80])
        let expectedSyncWord: [UInt8] = [0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,1]
        if syncWord != expectedSyncWord { return nil }
        
        // Extract fields
        func field(_ start: Int, _ count: Int) -> Int {
            var result = 0
            for k in 0..<count {
                result |= (Int(bits[start + k]) << k)
            }
            return result
        }
        
        let frames = field(0, 4) + 10 * field(8, 2)
        let seconds = field(16, 4) + 10 * field(24, 3)
        let minutes = field(32, 4) + 10 * field(40, 3)
        let hours = field(48, 4) + 10 * field(56, 2)
        let dropFrame = bits[10] == 1 ? 1 : 0
        
        // Validate ranges
        if frames > 29 || seconds > 59 || minutes > 59 || hours > 23 {
            return nil
        }
        
        // Check if any BCD digit is invalid (> 9)
        if field(0, 4) > 9 || field(8, 2) > 9 || 
           field(16, 4) > 9 || field(24, 3) > 9 ||
           field(32, 4) > 9 || field(40, 3) > 9 ||
           field(48, 4) > 9 || field(56, 2) > 9 {
            return nil
        }
        
        return [hours, minutes, seconds, frames, dropFrame]
    }
    
    /// 80 bits with user bits and flags 0 (except drop frame). [] for invalid times.
    public static func encode(hours: Int, minutes: Int, seconds: Int, frames: Int, dropFrame: Bool) -> [UInt8] {
        // Validate ranges
        guard hours >= 0 && hours <= 23 &&
              minutes >= 0 && minutes <= 59 &&
              seconds >= 0 && seconds <= 59 &&
              frames >= 0 && frames <= 29 else {
            return []
        }
        
        // Initialize 80 bits with zeros
        var bits = Array(repeating: UInt8(0), count: 80)
        
        // Helper function to set a field
        func setField(_ start: Int, _ value: Int, _ count: Int) {
            for k in 0..<count {
                let bitValue = (value >> k) & 1
                bits[start + k] = UInt8(bitValue)
            }
        }
        
        // Set the fields
        setField(0, frames % 10, 4)     // frames units
        setField(8, frames / 10, 2)     // frames tens
        setField(16, seconds % 10, 4)   // seconds units
        setField(24, seconds / 10, 3)   // seconds tens
        setField(32, minutes % 10, 4)   // minutes units
        setField(40, minutes / 10, 3)   // minutes tens
        setField(48, hours % 10, 4)      // hours units
        setField(56, hours / 10, 2)     // hours tens
        
        // Set drop frame flag
        bits[10] = dropFrame ? 1 : 0
        
        // Set sync word (bits 64...79)
        let syncWord: [UInt8] = [0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,1]
        for i in 0..<16 {
            bits[64 + i] = syncWord[i]
        }
        
        return bits
    }
}