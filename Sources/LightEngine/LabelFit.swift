import Foundation

public enum LabelFit {
    public static func fontSize(characters: Int, width: Double, maxSize: Double, minSize: Double) -> Double {
        if characters <= 0 {
            return maxSize
        }
        let s = width / (Double(characters) * 0.6)
        return min(maxSize, max(minSize, s))
    }
    
    public static func lines(characters: Int, width: Double, size: Double) -> Int {
        if characters <= 0 {
            return 1
        }
        let perLine = max(1, Int(width / (size * 0.6)))
        return (characters + perLine - 1) / perLine
    }
}