import Foundation

public enum DistanceLabel {
    public static func text(meters: Double, imperial: Bool) -> String {
        let m = abs(meters)
        
        if !imperial {
            // Metric: cm = Int((m * 100).rounded()). If cm < 100 → "\(cm) cm". Otherwise String(format: "%.2f m", m).
            let cm = Int((m * 100).rounded())
            if cm < 100 {
                return "\(cm) cm"
            } else {
                return String(format: "%.2f m", m)
            }
        } else {
            // Imperial: inches = Int((m / 0.0254).rounded()); feet = inches / 12; rest = inches % 12.
            let inches = Int((m / 0.0254).rounded())
            let feet = inches / 12
            let rest = inches % 12
            
            if feet == 0 {
                return "\(rest)\""
            } else if rest == 0 {
                return "\(feet)'"
            } else {
                return "\(feet)' \(rest)\""
            }
        }
    }
}