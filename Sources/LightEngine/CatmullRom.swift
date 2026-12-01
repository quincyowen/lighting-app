import Foundation

public enum CatmullRom {
    /// Point at t (0...1 across the whole path) on the spline through `points`, or nil.
    public static func point(_ points: [[Double]], t: Double) -> [Double]? {
        // Check for valid input
        guard points.count >= 2 else { return nil }
        guard !points[0].isEmpty else { return nil }
        guard points.allSatisfy({ $0.count == points[0].count }) else { return nil }
        
        let segments = points.count - 1
        
        // Clamp t to [0, 1] range
        let clampedT = max(0, min(1, t))
        let u = clampedT * Double(segments)
        var i = Int(floor(u))
        i = min(i, segments - 1)
        i = max(i, 0)
        let f = u - Double(i)
        
        // Get the four points for the spline calculation
        let p0 = points[max(i - 1, 0)]
        let p1 = points[i]
        let p2 = points[i + 1]
        let p3 = points[min(i + 2, points.count - 1)]
        
        // Calculate each coordinate using Catmull-Rom spline formula
        var result: [Double] = []
        for j in 0..<points[0].count {
            let coord = 0.5 * (
                2 * p1[j] +
                (p2[j] - p0[j]) * f +
                (2 * p0[j] - 5 * p1[j] + 4 * p2[j] - p3[j]) * f * f +
                (3 * p1[j] - p0[j] - 3 * p2[j] + p3[j]) * f * f * f
            )
            result.append(coord)
        }
        
        return result
    }
}