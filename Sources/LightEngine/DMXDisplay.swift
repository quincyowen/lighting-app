import Foundation

public enum DMXDisplay {
    public static func text(_ value: Double, mode: String) -> String {
        let v = min(1, max(0, value))
        let dmx = Int((v * 255).rounded())
        
        switch mode {
        case "percent":
            return "\(Int((v * 100).rounded()))%"
        case "dmx":
            return "\(dmx)"
        case "hex":
            return String(format: "%02X", dmx)
        default:
            return ""
        }
    }
}