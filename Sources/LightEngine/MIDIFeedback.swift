import Foundation

public enum MIDIFeedback {
    public static func note(channel: Int, note: Int, on: Bool, velocity: Int = 127) -> [UInt8] {
        let ch = min(16, max(1, channel)) - 1
        return [UInt8(0x90 | ch), UInt8(note & 0x7F), on ? UInt8(min(127, max(1, velocity))) : 0]
    }
    
    public static func cc(channel: Int, controller: Int, value: Double) -> [UInt8] {
        let ch = min(16, max(1, channel)) - 1
        let v01 = min(1, max(0, value))
        let v = Int((v01 * 127).rounded())
        return [UInt8(0xB0 | ch), UInt8(controller & 0x7F), UInt8(v)]
    }
    
    public static func cc14(channel: Int, controller: Int, value: Double) -> [UInt8] {
        let ch = min(16, max(1, channel)) - 1
        let v01 = min(1, max(0, value))
        let v14 = Int((v01 * 16383).rounded())
        let msb = v14 >> 7
        let lsb = v14 & 0x7F
        let c = controller & 0x1F
        return [UInt8(0xB0 | ch), UInt8(c), UInt8(msb), UInt8(0xB0 | ch), UInt8(c + 32), UInt8(lsb)]
    }
}