import Foundation

public enum MMCCommand {
    public static func command(_ code: UInt8, device: UInt8) -> [UInt8] {
        return [0xF0, 0x7F, device & 0x7F, 0x06, code & 0x7F, 0xF7]
    }
    
    public static func locate(hours: Int, minutes: Int, seconds: Int, frames: Int, rate: Int, device: UInt8) -> [UInt8]? {
        guard hours >= 0 && hours <= 23 &&
              minutes >= 0 && minutes <= 59 &&
              seconds >= 0 && seconds <= 59 &&
              frames >= 0 && frames <= 29 &&
              rate >= 0 && rate <= 3 else {
            return nil
        }
        
        let hourByte = UInt8(hours) & 0x1F
        let rateByte = UInt8(rate) << 5 | hourByte
        
        return [0xF0, 0x7F, device & 0x7F, 0x06, 0x44, 0x06, 0x01, rateByte, UInt8(minutes), UInt8(seconds), UInt8(frames), 0x00, 0xF7]
    }
    
    /// [device, command] or nil.
    public static func parse(_ bytes: [UInt8]) -> [Int]? {
        guard bytes.count == 6 &&
              bytes[0] == 0xF0 &&
              bytes[1] == 0x7F &&
              bytes[3] == 0x06 &&
              bytes[5] == 0xF7 else {
            return nil
        }
        
        return [Int(bytes[2]), Int(bytes[4])]
    }
    
    /// [hours, minutes, seconds, frames, rate] or nil.
    public static func parseLocate(_ bytes: [UInt8]) -> [Int]? {
        guard bytes.count == 13 &&
              bytes[0] == 0xF0 &&
              bytes[1] == 0x7F &&
              bytes[3] == 0x06 &&
              bytes[4] == 0x44 &&
              bytes[5] == 0x06 &&
              bytes[6] == 0x01 &&
              bytes[12] == 0xF7 else {
            return nil
        }
        
        let hr = bytes[7]
        let hours = Int(hr & 0x1F)
        let minutes = Int(bytes[8])
        let seconds = Int(bytes[9])
        let frames = Int(bytes[10])
        let rate = Int(hr >> 5)
        
        return [hours, minutes, seconds, frames, rate]
    }
}