import Foundation

public enum GamutClamp {
    /// p = [x, y]; triangle = three [x, y] corners.
    public static func inside(_ p: [Double], triangle: [[Double]]) -> Bool {
        // Validate input
        guard p.count == 2 && triangle.count == 3 &&
              triangle[0].count == 2 && triangle[1].count == 2 && triangle[2].count == 2 else {
            return false
        }
        
        let a = triangle[0]
        let b = triangle[1]
        let c = triangle[2]
        
        func cross(_ a: [Double], _ b: [Double], _ p: [Double]) -> Double {
            (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        }
        
        let d1 = cross(a, b, p)
        let d2 = cross(b, c, p)
        let d3 = cross(c, a, p)
        
        let hasNeg = d1 < 0 || d2 < 0 || d3 < 0
        let hasPos = d1 > 0 || d2 > 0 || d3 > 0
        
        return !(hasNeg && hasPos)
    }
    
    public static func clamp(_ p: [Double], triangle: [[Double]]) -> [Double] {
        // Validate input
        guard p.count == 2 && triangle.count == 3 &&
              triangle[0].count == 2 && triangle[1].count == 2 && triangle[2].count == 2 else {
            return p
        }
        
        func cross(_ a: [Double], _ b: [Double], _ p: [Double]) -> Double {
            (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        }
        
        // Check if point is already inside
        if inside(p, triangle: triangle) {
            return p
        }
        
        func dot(_ a: [Double], _ b: [Double]) -> Double {
            a[0] * b[0] + a[1] * b[1]
        }
        
        func distanceSquared(_ a: [Double], _ b: [Double]) -> Double {
            let dx = a[0] - b[0]
            let dy = a[1] - b[1]
            return dx * dx + dy * dy
        }
        
        func projectOntoSegment(_ p: [Double], _ a: [Double], _ b: [Double]) -> [Double] {
            let ab = [b[0] - a[0], b[1] - a[1]]
            let ap = [p[0] - a[0], p[1] - a[1]]
            
            let ab2 = dot(ab, ab)
            guard ab2 > 0 else {
                return a
            }
            
            let t = dot(ap, ab) / ab2
            let clampedT = max(0, min(1, t))
            
            return [a[0] + clampedT * ab[0], a[1] + clampedT * ab[1]]
        }
        
        // Project onto each edge and find the closest
        let edges = [(triangle[0], triangle[1]), (triangle[1], triangle[2]), (triangle[2], triangle[0])]
        var minDistanceSquared = Double.infinity
        var closestPoint = p
        
        for (start, end) in edges {
            let projected = projectOntoSegment(p, start, end)
            let distSquared = distanceSquared(p, projected)
            
            if distSquared < minDistanceSquared {
                minDistanceSquared = distSquared
                closestPoint = projected
            }
        }
        
        return closestPoint
    }
}