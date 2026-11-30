import Foundation

public enum TrussHang {
    /// Distances from the truss start.
    public static func positions(length: Double, count: Int, margin: Double) -> [Double] {
        guard count > 0 else { return [] }
        
        let usable = length - 2 * margin
        
        if count == 1 || usable <= 0 {
            return Array(repeating: length / 2, count: count)
        }
        
        var positions: [Double] = []
        for i in 0..<count {
            let position = margin + usable * Double(i) / Double(count - 1)
            positions.append(position)
        }
        
        return positions
    }
    
    public static func spacing(length: Double, count: Int, margin: Double) -> Double {
        guard count >= 2 else { return 0 }
        
        let usable = length - 2 * margin
        
        if usable <= 0 {
            return 0
        }
        
        return max(0, usable) / Double(count - 1)
    }
    
    public static func maxCount(length: Double, margin: Double, minSpacing: Double) -> Int {
        let usable = length - 2 * margin
        
        if usable < 0 {
            return 0
        }
        
        if usable == 0 {
            return 1
        }
        
        if minSpacing <= 0 {
            return 0
        }
        
        return Int(floor(usable / minSpacing + 1e-9)) + 1
    }
}