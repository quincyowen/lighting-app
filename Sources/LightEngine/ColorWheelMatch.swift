import Foundation

public enum ColorWheelMatch {
    /// rgb values 0...1.
    public static func distance(_ a: [Double], _ b: [Double]) -> Double {
        guard a.count == 3 && b.count == 3 else {
            return .infinity
        }
        
        let rm = (a[0] + b[0]) / 2
        let dr = a[0] - b[0]
        let dg = a[1] - b[1]
        let db = a[2] - b[2]
        
        return sqrt((2 + rm) * dr * dr + 4 * dg * dg + (3 - rm) * db * db)
    }
    
    /// Index of the closest slot, or nil if no usable slot or the best distance is above maxDistance.
    public static func nearest(target: [Double], slots: [[Double]], maxDistance: Double) -> Int? {
        guard target.count == 3 else {
            return nil
        }
        
        var bestDistance = Double.infinity
        var bestIndex: Int?
        
        for (index, slot) in slots.enumerated() {
            guard slot.count == 3 else {
                continue
            }
            
            let distance = ColorWheelMatch.distance(target, slot)
            if distance < bestDistance {
                bestDistance = distance
                bestIndex = index
            }
        }
        
        return bestDistance <= maxDistance ? bestIndex : nil
    }
}