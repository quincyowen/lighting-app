import Foundation

public enum SnapValue {
    public static func step(_ value: Double, step: Double, origin: Double = 0) -> Double {
        if step <= 0 {
            return value
        } else {
            let adjustedValue = (value - origin) / step
            let roundedValue = adjustedValue.rounded()
            return origin + roundedValue * step
        }
    }

    public static func nearest(_ value: Double, options: [Double]) -> Double? {
        guard !options.isEmpty else {
            return nil
        }
        
        var closestOption = options[0]
        var smallestDifference = abs(options[0] - value)
        
        for option in options {
            let difference = abs(option - value)
            if difference < smallestDifference {
                smallestDifference = difference
                closestOption = option
            }
        }
        
        return closestOption
    }
}
