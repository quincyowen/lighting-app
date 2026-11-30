import Foundation

public enum MIDICCName {
    public static func name(_ cc: Int) -> String {
        switch cc {
        case 0: return "Bank Select"
        case 1: return "Modulation"
        case 2: return "Breath"
        case 4: return "Foot"
        case 5: return "Portamento Time"
        case 7: return "Volume"
        case 8: return "Balance"
        case 10: return "Pan"
        case 11: return "Expression"
        case 32: return "Bank Select LSB"
        case 64: return "Sustain"
        case 65: return "Portamento"
        case 66: return "Sostenuto"
        case 67: return "Soft Pedal"
        case 120: return "All Sound Off"
        case 121: return "Reset All Controllers"
        case 123: return "All Notes Off"
        default:
            if cc >= 0 && cc <= 127 {
                return "CC \(cc)"
            } else {
                return "Invalid"
            }
        }
    }
}
