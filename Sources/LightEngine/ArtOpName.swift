import Foundation

public enum ArtOpName {
    /// OpCode from the two bytes at offsets 8 and 9 (little-endian).
    public static func opcode(lo: UInt8, hi: UInt8) -> Int {
        return Int(lo) | Int(hi) << 8
    }
    
    public static func name(_ opcode: Int) -> String {
        switch opcode {
        case 0x2000: return "ArtPoll"
        case 0x2100: return "ArtPollReply"
        case 0x2300: return "ArtDiagData"
        case 0x2400: return "ArtCommand"
        case 0x5000: return "ArtDmx"
        case 0x5100: return "ArtNzs"
        case 0x5200: return "ArtSync"
        case 0x6000: return "ArtAddress"
        case 0x7000: return "ArtInput"
        case 0x8000: return "ArtTodRequest"
        case 0x8100: return "ArtTodData"
        case 0x8200: return "ArtTodControl"
        case 0x8300: return "ArtRdm"
        case 0x8400: return "ArtRdmSub"
        case 0x9700: return "ArtTimeCode"
        case 0x9900: return "ArtTrigger"
        case 0...0xFFFF: return String(format: "Op 0x%04X", opcode)
        default: return "Invalid"
        }
    }
}
