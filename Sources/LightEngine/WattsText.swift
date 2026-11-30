import Foundation

public enum WattsText {
    public static func text(_ watts: Double) -> String {
        let w = max(0, watts)
        let r = Int(w.rounded())
        
        if r < 1000 {
            return "\(r) W"
        } else if r < 10000 {
            return String(format: "%.1f kW", w / 1000)
        } else {
            return String(format: "%.0f kW", w / 1000)
        }
    }
}
