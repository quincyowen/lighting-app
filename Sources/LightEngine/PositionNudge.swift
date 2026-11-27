import Foundation

public enum PositionNudge {
    public static func apply(_ value: Double, steps: Int, fine: Bool) -> Double {
        let size = fine ? 0.001 : 0.01
        return min(1, max(0, value + Double(steps) * size))
    }
    
    public static func direction(key: String) -> [Int] {
        switch key {
        case "left": return [-1, 0]
        case "right": return [1, 0]
        case "up": return [0, 1]
        case "down": return [0, -1]
        default: return [0, 0]
        }
    }
}