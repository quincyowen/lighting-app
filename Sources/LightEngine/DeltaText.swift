import Foundation

public enum DeltaText {
    public static func text(from: Double, to: Double) -> String {
        let d = Int(((to - from) * 100).rounded())
        if d > 0 {
            return "+\(d)%"
        } else if d < 0 {
            return "\(d)%"
        } else {
            return "±0%"
        }
    }
}
