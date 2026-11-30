import Foundation

public enum AmberSplit {
    /// [r, g, b, a]
    public static func split(red: Double, green: Double, blue: Double) -> [Double] {
        let clampedRed = red.clamped(to: 0...1)
        let clampedGreen = green.clamped(to: 0...1)
        let clampedBlue = blue.clamped(to: 0...1)
        
        let a = min(clampedRed, 2 * clampedGreen)
        return [clampedRed - a, clampedGreen - 0.5 * a, clampedBlue, a]
    }
    
    /// [r, g, b]
    public static func merge(red: Double, green: Double, blue: Double, amber: Double) -> [Double] {
        let clampedRed = red.clamped(to: 0...1)
        let clampedGreen = green.clamped(to: 0...1)
        let clampedBlue = blue.clamped(to: 0...1)
        let clampedAmber = amber.clamped(to: 0...1)
        
        return [min(1, clampedRed + clampedAmber), min(1, clampedGreen + 0.5 * clampedAmber), clampedBlue]
    }
}

extension Double {
    fileprivate func clamped(to range: ClosedRange<Double>) -> Double {
        return max(range.lowerBound, min(range.upperBound, self))
    }
}