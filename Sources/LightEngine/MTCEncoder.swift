import Foundation

public enum MTCEncoder {
    /// rate: 0 = 24 fps, 1 = 25, 2 = 29.97 drop-frame, 3 = 30.
    public static func fullFrame(hours: Int, minutes: Int, seconds: Int, frames: Int, rate: Int) -> [UInt8]? {
        // Validate inputs
        guard rate >= 0 && rate <= 3 else { return nil }
        guard hours >= 0 && hours <= 23 else { return nil }
        guard minutes >= 0 && minutes <= 59 else { return nil }
        guard seconds >= 0 && seconds <= 59 else { return nil }
        
        let fps = [24, 25, 30, 30][rate]
        guard frames >= 0 && frames < fps else { return nil }
        
        // Build the full frame message
        let rateByte = rate << 5 | hours
        return [0xF0, 0x7F, 0x7F, 0x01, 0x01, UInt8(rateByte), UInt8(minutes), UInt8(seconds), UInt8(frames), 0xF7]
    }
    
    public static func quarterFrames(hours: Int, minutes: Int, seconds: Int, frames: Int, rate: Int) -> [[UInt8]]? {
        // Validate inputs
        guard rate >= 0 && rate <= 3 else { return nil }
        guard hours >= 0 && hours <= 23 else { return nil }
        guard minutes >= 0 && minutes <= 59 else { return nil }
        guard seconds >= 0 && seconds <= 59 else { return nil }
        
        let fps = [24, 25, 30, 30][rate]
        guard frames >= 0 && frames < fps else { return nil }
        
        // Extract nibbles
        let frameNibble1 = frames & 0xF
        let frameNibble2 = (frames >> 4) & 0x1
        let secondsNibble1 = seconds & 0xF
        let secondsNibble2 = (seconds >> 4) & 0x3
        let minutesNibble1 = minutes & 0xF
        let minutesNibble2 = (minutes >> 4) & 0x3
        let hoursNibble1 = hours & 0xF
        let hoursNibble2 = (hours >> 4) & 0x1
        let rateNibble = (rate << 1) | hoursNibble2
        
        // Build the 8 quarter frame messages
        let messages: [[UInt8]] = [
            [0xF1, UInt8(0x00 | frameNibble1)],      // Piece 0: frames low nibble
            [0xF1, UInt8(0x10 | frameNibble2)],      // Piece 1: frames high bit
            [0xF1, UInt8(0x20 | secondsNibble1)],    // Piece 2: seconds low nibble
            [0xF1, UInt8(0x30 | secondsNibble2)],    // Piece 3: seconds high bits
            [0xF1, UInt8(0x40 | minutesNibble1)],    // Piece 4: minutes low nibble
            [0xF1, UInt8(0x50 | minutesNibble2)],    // Piece 5: minutes high bits
            [0xF1, UInt8(0x60 | hoursNibble1)],      // Piece 6: hours low nibble
            [0xF1, UInt8(0x70 | rateNibble)]         // Piece 7: rate and hours high bit
        ]
        
        return messages
    }
}