import Foundation

public enum SwipeChase {
    public static func levels(count: Int, origin: Int, speed: Double, width: Double, t: Double) -> [Double] {
        let w = width <= 0 ? 1 : width
        let front = speed * t
        
        return (0..<count).map { i in
            let d = Double(abs(i - origin))
            return max(0, 1 - abs(d - front) / w)
        }
    }
    
    public static func isFinished(count: Int, origin: Int, speed: Double, width: Double, t: Double) -> Bool {
        let w = width <= 0 ? 1 : width
        let front = speed * t
        let maxDistance = Double(max(origin, count - 1 - origin))
        return front - w > maxDistance
    }
    
    public static func levels2D(cols: Int, rows: Int, originCol: Int, originRow: Int, speed: Double, width: Double, t: Double) -> [Double] {
        let w = width <= 0 ? 1 : width
        let front = speed * t
        
        return (0..<rows).flatMap { row in
            (0..<cols).map { col in
                let d = sqrt(Double((col - originCol)*(col - originCol) + (row - originRow)*(row - originRow)))
                return max(0, 1 - abs(d - front) / w)
            }
        }
    }
}