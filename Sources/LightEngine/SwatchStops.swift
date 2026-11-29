import Foundation

public enum SwatchStops {
    public struct RGB: Equatable {
        public let r: Double
        public let g: Double
        public let b: Double
        public init(r: Double, g: Double, b: Double) {
            self.r = r
            self.g = g
            self.b = b
        }
    }
    /// Up to maxStops distinct colors in first-seen order.
    public static func distinct(_ colors: [RGB], maxStops: Int, tolerance: Double = 0.02) -> [RGB] {
        guard maxStops > 0 else { return [] }
        
        var result: [RGB] = []
        
        for color in colors {
            let isDistinct = result.allSatisfy { existingColor in
                abs(existingColor.r - color.r) > tolerance ||
                abs(existingColor.g - color.g) > tolerance ||
                abs(existingColor.b - color.b) > tolerance
            }
            
            if isDistinct {
                result.append(color)
            }
            
            if result.count == maxStops {
                break
            }
        }
        
        return result
    }
    /// Gradient positions for n stops.
    public static func positions(_ n: Int) -> [Double] {
        guard n > 0 else { return [] }
        guard n != 1 else { return [0.5] }
        
        return (0..<n).map { Double($0) / Double(n - 1) }
    }
}