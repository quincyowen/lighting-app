import Foundation

public enum BeamAngleText {
    public static func text(minAngle: Double, maxAngle: Double?) -> String {
        if minAngle <= 0 || (maxAngle != nil && maxAngle! <= 0) {
            return "--"
        }
        
        let formatAngle: (Double) -> String = { angle in
            if angle == angle.rounded() {
                return "\(Int(angle))°"
            } else {
                return String(format: "%.1f°", angle)
            }
        }
        
        if let maxAngle = maxAngle, maxAngle != minAngle {
            let lo = min(minAngle, maxAngle)
            let hi = max(minAngle, maxAngle)
            return "\(formatAngle(lo))–\(formatAngle(hi))"
        } else {
            return formatAngle(minAngle)
        }
    }
}
