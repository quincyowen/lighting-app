import Foundation

public enum ArtNetTimeCode {
    public struct Value: Equatable {
        public var hours: Int
        public var minutes: Int
        public var seconds: Int
        public var frames: Int
        /// 0 = Film 24, 1 = EBU 25, 2 = DF 29.97, 3 = SMPTE 30.
        public var type: Int
        public init(hours: Int, minutes: Int, seconds: Int, frames: Int, type: Int) {
            self.hours = hours
            self.minutes = minutes
            self.seconds = seconds
            self.frames = frames
            self.type = type
        }
    }
    
    public static func encode(_ value: Value) -> [UInt8] {
        var result = [UInt8](repeating: 0, count: 19)
        // Header: "Art-Net" + null byte
        result[0] = 0x41 // 'A'
        result[1] = 0x72 // 'r'
        result[2] = 0x74 // 't'
        result[3] = 0x2D // '-'
        result[4] = 0x4E // 'N'
        result[5] = 0x65 // 'e'
        result[6] = 0x74 // 't'
        result[7] = 0x00 // null byte
        
        // OpCode TimeCode (0x9700)
        result[8] = 0x00
        result[9] = 0x97
        
        // Protocol version
        result[11] = 14
        
        // Time code data
        result[14] = UInt8(clamping: value.frames)
        result[15] = UInt8(clamping: value.seconds)
        result[16] = UInt8(clamping: value.minutes)
        result[17] = UInt8(clamping: value.hours)
        result[18] = UInt8(clamping: value.type)
        
        return result
    }
    
    public static func decode(_ bytes: [UInt8]) -> Value? {
        // Check header and packet structure
        guard bytes.count >= 19 else { return nil }
        guard bytes[0] == 0x41 && bytes[1] == 0x72 && bytes[2] == 0x74 && bytes[3] == 0x2D && bytes[4] == 0x4E && bytes[5] == 0x65 && bytes[6] == 0x74 && bytes[7] == 0x00 else { return nil }
        guard bytes[8] == 0x00 && bytes[9] == 0x97 else { return nil }
        guard bytes[18] >= 0 && bytes[18] <= 3 else { return nil }
        
        // Decode time code data
        return Value(
            hours: Int(bytes[17]),
            minutes: Int(bytes[16]),
            seconds: Int(bytes[15]),
            frames: Int(bytes[14]),
            type: Int(bytes[18])
        )
    }
    
    public static func encodeSync() -> [UInt8] {
        var result = [UInt8](repeating: 0, count: 14)
        // Header: "Art-Net" + null byte
        result[0] = 0x41 // 'A'
        result[1] = 0x72 // 'r'
        result[2] = 0x74 // 't'
        result[3] = 0x2D // '-'
        result[4] = 0x4E // 'N'
        result[5] = 0x65 // 'e'
        result[6] = 0x74 // 't'
        result[7] = 0x00 // null byte
        
        // OpCode Sync (0x5200)
        result[8] = 0x00
        result[9] = 0x52
        
        // Protocol version
        result[11] = 14
        
        return result
    }
    
    public static func fps(type: Int) -> Double {
        switch type {
        case 0: return 24
        case 1: return 25
        case 2: return 29.97
        case 3: return 30
        default: return 30
        }
    }
}