import Foundation

public enum ZoomAngle {
    public static func angle(value: Double, minAngle: Double, maxAngle: Double, narrowAtZero: Bool = true) -> Double {
        let v = max(0, min(1, value))
        let t = narrowAtZero ? v : 1 - v
        return minAngle + (maxAngle - minAngle) * t
    }
    
    public static func value(angle: Double, minAngle: Double, maxAngle: Double, narrowAtZero: Bool = true) -> Double {
        if maxAngle == minAngle {
            return 0
        }
        let t = max(0, min(1, (angle - minAngle) / (maxAngle - minAngle)))
        return narrowAtZero ? t : 1 - t
    }
}