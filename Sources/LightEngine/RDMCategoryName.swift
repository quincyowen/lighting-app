import Foundation

public enum RDMCategoryName {
    public static func name(_ category: Int) -> String {
        if category < 0 || category > 0xFFFF {
            return "Invalid"
        }
        
        let hi = category >> 8
        
        switch hi {
        case 0x00:
            return "Not declared"
        case 0x01:
            return "Fixture"
        case 0x02:
            return "Fixture accessory"
        case 0x03:
            return "Projector"
        case 0x04:
            return "Atmospheric"
        case 0x05:
            return "Dimmer"
        case 0x06:
            return "Power"
        case 0x07:
            return "Scenic"
        case 0x08:
            return "Data distribution"
        case 0x09:
            return "Audio-visual"
        case 0x0A:
            return "Monitoring"
        case 0x70:
            return "Control"
        case 0x71:
            return "Test equipment"
        case 0x7F:
            return "Other"
        default:
            return "Unknown"
        }
    }
}
