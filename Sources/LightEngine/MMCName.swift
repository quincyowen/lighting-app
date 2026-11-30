import Foundation

public enum MMCName {
    public static func name(_ command: Int) -> String {
        switch command {
        case 0x01: return "Stop"
        case 0x02: return "Play"
        case 0x03: return "Deferred Play"
        case 0x04: return "Fast Forward"
        case 0x05: return "Rewind"
        case 0x06: return "Record Strobe"
        case 0x07: return "Record Exit"
        case 0x08: return "Record Pause"
        case 0x09: return "Pause"
        case 0x0A: return "Eject"
        case 0x0B: return "Chase"
        case 0x0D: return "MMC Reset"
        case 0x44: return "Locate"
        case 0...127: return String(format: "Command 0x%02X", command)
        default: return "Invalid"
        }
    }
}
