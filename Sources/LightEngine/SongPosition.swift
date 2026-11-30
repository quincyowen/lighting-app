import Foundation

public enum SongPosition {
    public static func sixteenths(lsb: UInt8, msb: UInt8) -> Int {
        return Int(msb & 0x7F) << 7 | Int(lsb & 0x7F)
    }
    
    public static func text(lsb: UInt8, msb: UInt8) -> String {
        let sixteenths = sixteenths(lsb: lsb, msb: msb)
        let bar = sixteenths / 16 + 1
        let beat = (sixteenths / 4) % 4 + 1
        let step = sixteenths % 4 + 1
        return "\(bar).\(beat).\(step)"
    }
}
