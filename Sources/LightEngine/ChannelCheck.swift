import Foundation

public enum ChannelCheck {
    /// A 512-channel frame with only `channel` (1-based within the fixture) at `level`; every other slot 0.
    public static func frame(address: Int, footprint: Int, channel: Int, level: UInt8 = 255) -> [UInt8]?
    {
        // Check bounds
        guard address >= 1 && footprint >= 1 && address + footprint - 1 <= 512 && channel >= 1 && channel <= footprint else {
            return nil
        }
        
        // Create a frame of 512 zeros
        var frame = Array(repeating: UInt8(0), count: 512)
        
        // Set the specified channel to the level
        let index = (address - 1) + (channel - 1)
        frame[index] = level
        
        return frame
    }
    
    /// Next channel when stepping by delta, wrapping within 1...footprint.
    public static func step(_ channel: Int, footprint: Int, by delta: Int) -> Int
    {
        // If footprint is less than 1, return 1
        guard footprint >= 1 else {
            return 1
        }
        
        // Calculate next channel with wrapping
        let nextChannel = ((channel - 1 + delta) % footprint + footprint) % footprint + 1
        return nextChannel
    }
}