import Foundation

public enum MetricImperialText {
    public static func feetInches(meters: Double) -> String {
        let totalInches = Int((max(0, meters) / 0.0254).rounded())
        let feet = totalInches / 12
        let inches = totalInches % 12
        return "\(feet)' \(inches)\""
    }
    
    public static func text(meters: Double) -> String {
        let m = max(0, meters)
        return String(format: "%.2f m", m) + " (" + feetInches(meters: m) + ")"
    }
}
