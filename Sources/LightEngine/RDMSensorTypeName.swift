import Foundation

public enum RDMSensorTypeName {
    public static func name(_ type: Int) -> String {
        switch type {
        case 0x00: return "Temperature"
        case 0x01: return "Voltage"
        case 0x02: return "Current"
        case 0x03: return "Frequency"
        case 0x04: return "Resistance"
        case 0x05: return "Pressure"
        case 0x06: return "Mass"
        case 0x07: return "Length"
        case 0x08: return "Area"
        case 0x09: return "Volume"
        case 0x0A: return "Density"
        case 0x0B: return "Velocity"
        case 0x0C: return "Acceleration"
        case 0x0D: return "Force"
        case 0x0E: return "Energy"
        case 0x0F: return "Power"
        case 0x7F: return "Other"
        case 0...255: return String(format: "Sensor type 0x%02X", type)
        default: return "Invalid"
        }
    }
}
