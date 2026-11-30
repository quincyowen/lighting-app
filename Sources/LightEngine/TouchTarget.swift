import Foundation

public enum TouchTarget {
    /// Grow a rect around its centre so width and height are each at least minSize. Returns [x, y, w, h].
    public static func expanded(x: Double, y: Double, width: Double, height: Double, minSize: Double = 44) -> [Double] {
        let w2 = max(width, minSize)
        let h2 = max(height, minSize)
        return [x - (w2 - width) / 2, y - (h2 - height) / 2, w2, h2]
    }
    
    /// Index of the target ([x, y, w, h]) containing the point, edges included, checking the LAST target first (topmost).
    public static func hit(x: Double, y: Double, targets: [[Double]]) -> Int? {
        for i in stride(from: targets.count - 1, through: 0, by: -1) {
            let target = targets[i]
            if target.count != 4 {
                continue
            }
            let minX = target[0]
            let minY = target[1]
            let maxX = minX + target[2]
            let maxY = minY + target[3]
            
            if minX <= x && x <= maxX && minY <= y && y <= maxY {
                return i
            }
        }
        return nil
    }
}