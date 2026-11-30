import Foundation

public enum MIDIStatusName {
    public static func name(_ status: Int) -> String {
        guard status >= 0 && status <= 255 else {
            return "Invalid"
        }
        
        if status < 0x80 {
            return "Data"
        }
        
        switch status & 0xF0 {
        case 0x80:
            return "Note Off ch \((status & 0x0F) + 1)"
        case 0x90:
            return "Note On ch \((status & 0x0F) + 1)"
        case 0xA0:
            return "Poly Pressure ch \((status & 0x0F) + 1)"
        case 0xB0:
            return "Control Change ch \((status & 0x0F) + 1)"
        case 0xC0:
            return "Program Change ch \((status & 0x0F) + 1)"
        case 0xD0:
            return "Channel Pressure ch \((status & 0x0F) + 1)"
        case 0xE0:
            return "Pitch Bend ch \((status & 0x0F) + 1)"
        case 0xF0:
            switch status {
            case 0xF0:
                return "SysEx"
            case 0xF8:
                return "Clock"
            case 0xFA:
                return "Start"
            case 0xFB:
                return "Continue"
            case 0xFC:
                return "Stop"
            case 0xFE:
                return "Active Sensing"
            case 0xFF:
                return "Reset"
            default:
                return "System"
            }
        default:
            return "Invalid"
        }
    }
}
