import Foundation

public enum RDMNackText {
    public static func text(reason: Int) -> String {
        switch reason {
        case 0x0000: return "Unknown PID"
        case 0x0001: return "Format error"
        case 0x0002: return "Hardware fault"
        case 0x0003: return "Proxy reject"
        case 0x0004: return "Write protected"
        case 0x0005: return "Unsupported command class"
        case 0x0006: return "Data out of range"
        case 0x0007: return "Buffer full"
        case 0x0008: return "Packet size unsupported"
        case 0x0009: return "Sub-device out of range"
        case 0x000A: return "Proxy buffer full"
        case 0...0xFFFF: return String(format: "NACK 0x%04X", reason)
        default: return "Invalid"
        }
    }
}
