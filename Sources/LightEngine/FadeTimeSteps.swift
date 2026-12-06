import Foundation

public enum FadeTimeSteps {
    public static let steps: [Double] = [0, 0.5, 1, 2, 3, 5, 10, 15, 30, 60]
    
    public static func next(after time: Double) -> Double {
        for step in steps {
            if step > time + 1e-9 {
                return step
            }
        }
        return steps.last!
    }
    
    public static func previous(before time: Double) -> Double {
        for step in steps.reversed() {
            if step < time - 1e-9 {
                return step
            }
        }
        return steps.first!
    }
    
    public static func nearest(to time: Double) -> Double {
        var nearest = steps[0]
        var minDiff = abs(steps[0] - time)
        
        for step in steps {
            let diff = abs(step - time)
            if diff < minDiff || (diff == minDiff && step < nearest) {
                minDiff = diff
                nearest = step
            }
        }
        
        return nearest
    }
}