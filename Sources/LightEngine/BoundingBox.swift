import Foundation

public enum BoundingBox {
    /// [minX, minY, maxX, maxY], or nil when there are no usable points.
    public static func of(_ points: [[Double]]) -> [Double]? {
        var minX: Double = .infinity
        var minY: Double = .infinity
        var maxX: Double = -.infinity
        var maxY: Double = -.infinity
        
        for point in points {
            guard point.count >= 2 else { continue }
            let x = point[0]
            let y = point[1]
            
            if x < minX { minX = x }
            if y < minY { minY = y }
            if x > maxX { maxX = x }
            if y > maxY { maxY = y }
        }
        
        if minX == .infinity || minY == .infinity || maxX == -.infinity || maxY == -.infinity {
            return nil
        }
        
        return [minX, minY, maxX, maxY]
    }
    
    public static func center(_ box: [Double]) -> [Double] {
        guard box.count >= 4 else { return [0, 0] }
        let centerX = (box[0] + box[2]) / 2
        let centerY = (box[1] + box[3]) / 2
        return [centerX, centerY]
    }
    
    public static func contains(_ box: [Double], x: Double, y: Double) -> Bool {
        guard box.count >= 4 else { return false }
        return x >= box[0] && x <= box[2] && y >= box[1] && y <= box[3]
    }
    
    public static func padded(_ box: [Double], by amount: Double) -> [Double] {
        guard box.count >= 4 else { return box }
        let minX = box[0] - amount
        let minY = box[1] - amount
        let maxX = box[2] + amount
        let maxY = box[3] + amount
        return [minX, minY, maxX, maxY]
    }
}
