import Foundation

public enum RDMUnitText {
    public static func symbol(_ unit: Int) -> String {
        switch unit {
        case 0: return ""
        case 1: return "°C"
        case 2: return "V DC"
        case 3: return "V AC peak"
        case 4: return "V AC"
        case 5: return "A DC"
        case 6: return "A AC peak"
        case 7: return "A AC"
        case 8: return "Hz"
        case 9: return "Ω"
        case 10: return "W"
        default: return "?"
        }
    }
    
    public static func text(value: Int, unit: Int) -> String {
        let s = symbol(unit)
        if s.isEmpty {
            return "\(value)"
        } else {
            return "\(value) \(s)"
        }
    }
}
