import Foundation

public enum PiecewiseLinear {
    /// points are [x, y] pairs.
    public static func value(at x: Double, points: [[Double]]) -> Double {
        let filteredPoints = points.filter { $0.count >= 2 }.sorted { $0[0] < $1[0] }
        
        guard let firstPoint = filteredPoints.first, let lastPoint = filteredPoints.last else {
            return 0
        }
        
        if x <= firstPoint[0] {
            return firstPoint[1]
        } else if x >= lastPoint[0] {
            return lastPoint[1]
        }
        
        for i in 0..<filteredPoints.count - 1 {
            let p0 = filteredPoints[i]
            let p1 = filteredPoints[i + 1]
            
            if p0[0] <= x && x <= p1[0] {
                if p0[0] == p1[0] {
                    return p1[1]
                } else {
                    let y0 = p0[1]
                    let y1 = p1[1]
                    let x0 = p0[0]
                    let x1 = p1[0]
                    
                    let interpolatedValue = y0 + (x - x0) / (x1 - x0) * (y1 - y0)
                    return interpolatedValue
                }
            }
        }
        
        return 0
    }
}
