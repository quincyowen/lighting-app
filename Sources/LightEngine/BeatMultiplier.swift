import Foundation

public enum BeatMultiplier {
    public static let steps: [Double] = [0.25, 0.5, 1, 2, 4]
    
    public static func label(_ multiplier: Double) -> String {
        if multiplier <= 0 {
            return "0"
        } else if multiplier < 1 {
            return "1/\(Int((1 / multiplier).rounded()))"
        } else {
            return "\(Int(multiplier))x"
        }
    }
    
    public static func step(_ multiplier: Double, up: Bool) -> Double {
        // Find the index of the closest step
        var closestIndex = 0
        var minDiff = abs(steps[0] - multiplier)
        
        for (index, step) in steps.enumerated() {
            let diff = abs(step - multiplier)
            if diff < minDiff || (diff == minDiff && index < closestIndex) {
                minDiff = diff
                closestIndex = index
            }
        }
        
        if up {
            return steps[min(closestIndex + 1, 4)]
        } else {
            return steps[max(closestIndex - 1, 0)]
        }
    }
}