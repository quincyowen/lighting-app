import Foundation

public struct PathPoint: Equatable {
    public var x: Double
    public var y: Double
    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

public enum PathSimplify {
    /// Perpendicular distance from p to the line through a and b (distance to a when a == b).
    public static func distance(_ p: PathPoint, _ a: PathPoint, _ b: PathPoint) -> Double {
        let dx = b.x - a.x
        let dy = b.y - a.y
        let len = sqrt(dx * dx + dy * dy)
        
        if len == 0 {
            return sqrt((p.x - a.x) * (p.x - a.x) + (p.y - a.y) * (p.y - a.y))
        }
        
        return abs(dy * p.x - dx * p.y + b.x * a.y - b.y * a.x) / len
    }
    
    /// Keeps the first and last point and every point needed to stay within tolerance.
    public static func simplify(_ points: [PathPoint], tolerance: Double) -> [PathPoint] {
        if points.count <= 2 {
            return points
        }
        
        let first = points[0]
        let last = points[points.count - 1]
        
        var maxDistance = 0.0
        var maxIndex = 0
        
        // Find the index with the largest distance
        for i in 1..<points.count - 1 {
            let dist = distance(points[i], first, last)
            if dist > maxDistance {
                maxDistance = dist
                maxIndex = i
            }
        }
        
        if maxDistance > tolerance {
            // Recursively simplify left and right parts
            let left = simplify(Array(points[0...maxIndex]), tolerance: tolerance)
            let right = simplify(Array(points[maxIndex...points.count - 1]), tolerance: tolerance)
            
            // Return left without its last point + right
            return Array(left[0..<left.count - 1]) + right
        } else {
            return [first, last]
        }
    }
}