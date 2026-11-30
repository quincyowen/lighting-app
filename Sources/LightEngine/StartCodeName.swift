import Foundation

public enum StartCodeName {
    public static func name(_ code: Int) -> String {
        switch code {
        case 0x00:
            return "Dimmer data"
        case 0xCC:
            return "RDM"
        case 0x17:
            return "Text"
        case 0xCF:
            return "System info"
        case 0xDD:
            return "Per-address priority"
        case 0x91:
            return "Manufacturer ID"
        case 0...255:
            return "Alternate 0x" + String(format: "%02X", code)
        default:
            return "Invalid"
        }
    }
}
