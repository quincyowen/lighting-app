import Foundation

public struct OutlinePoint: Equatable, Hashable {
    public var x: Double
    public var y: Double
    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

public enum GroupOutline {
    /// Convex hull, counter-clockwise, starting at the point with the lowest x (then lowest y). Points on a hull edge are dropped.
    public static func hull(_ points: [OutlinePoint]) -> [OutlinePoint] {
        // Remove duplicates and sort
        let uniquePoints = Array(Set(points)).sorted { p1, p2 in
            if p1.x != p2.x {
                return p1.x < p2.x
            }
            return p1.y < p2.y
        }
        
        guard uniquePoints.count > 2 else {
            return uniquePoints
        }
        
        // Andrew's monotone chain algorithm
        var lower: [OutlinePoint] = []
        for p in uniquePoints {
            while lower.count >= 2 && cross(lower[lower.count - 2], lower[lower.count - 1], p) <= 0 {
                lower.removeLast()
            }
            lower.append(p)
        }
        
        var upper: [OutlinePoint] = []
        for p in uniquePoints.reversed() {
            while upper.count >= 2 && cross(upper[upper.count - 2], upper[upper.count - 1], p) <= 0 {
                upper.removeLast()
            }
            upper.append(p)
        }
        
        // Remove the last point of each half (it's duplicated)
        lower.removeLast()
        upper.removeLast()
        
        return lower + upper
    }
    
    /// hull(points) with every hull point moved `margin` further away from the hull's centre.
    public static func padded(_ points: [OutlinePoint], margin: Double) -> [OutlinePoint] {
        let h = hull(points)
        guard !h.isEmpty else { return [] }
        
        // Calculate center
        let centerX = h.reduce(0.0) { $0 + $1.x } / Double(h.count)
        let centerY = h.reduce(0.0) { $0 + $1.y } / Double(h.count)
        let center = OutlinePoint(x: centerX, y: centerY)
        
        return h.map { p in
            let dx = p.x - center.x
            let dy = p.y - center.y
            let len = sqrt(dx * dx + dy * dy)
            
            if len == 0 {
                return p
            }
            
            return OutlinePoint(
                x: p.x + dx / len * margin,
                y: p.y + dy / len * margin
            )
        }
    }
    
    private static func cross(_ o: OutlinePoint, _ a: OutlinePoint, _ b: OutlinePoint) -> Double {
        return (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x)
    }
}