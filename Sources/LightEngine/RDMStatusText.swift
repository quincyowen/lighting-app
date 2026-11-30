import Foundation

public enum RDMStatusText {
    public static func text(type: Int) -> String {
        switch type {
        case 0x00:
            return "None"
        case 0x01:
            return "Get last message"
        case 0x02:
            return "Advisory"
        case 0x03:
            return "Warning"
        case 0x04:
            return "Error"
        case 0x12:
            return "Advisory (cleared)"
        case 0x13:
            return "Warning (cleared)"
        case 0x14:
            return "Error (cleared)"
        default:
            return "Unknown"
        }
    }
}
