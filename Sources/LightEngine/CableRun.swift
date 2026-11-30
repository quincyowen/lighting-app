import Foundation

public enum CableRun {
    /// points are [x, y] or [x, y, z] in metres.
    public static func length(_ points: [[Double]]) -> Double {
        guard points.count >= 2 else {
            return 0
        }
        
        var totalLength = 0.0
        var validPoints: [[Double]] = []
        
        // Filter out points with fewer than 2 values
        for point in points {
            if point.count >= 2 {
                validPoints.append(point)
            }
        }
        
        // If we have less than 2 valid points, return 0
        if validPoints.count < 2 {
            return 0
        }
        
        for i in 0..<(validPoints.count - 1) {
            let currentPoint = validPoints[i]
            let nextPoint = validPoints[i + 1]
            
            // Handle missing z coordinate
            let x1 = currentPoint.count >= 1 ? currentPoint[0] : 0
            let y1 = currentPoint.count >= 2 ? currentPoint[1] : 0
            let z1 = currentPoint.count >= 3 ? currentPoint[2] : 0
            
            let x2 = nextPoint.count >= 1 ? nextPoint[0] : 0
            let y2 = nextPoint.count >= 2 ? nextPoint[1] : 0
            let z2 = nextPoint.count >= 3 ? nextPoint[2] : 0
            
            let dx = x2 - x1
            let dy = y2 - y1
            let dz = z2 - z1
            
            let segmentLength = sqrt(dx * dx + dy * dy + dz * dz)
            totalLength += segmentLength
        }
        
        return totalLength
    }
    
    public static func cables(needed: Double, stock: [Double]) -> [Double] {
        // Filter out non-positive lengths and sort ascending
        let lengths = stock.filter { $0 > 0 }.sorted()
        
        // Handle edge cases
        if lengths.isEmpty || needed <= 0 {
            return []
        }
        
        var result: [Double] = []
        var remaining = needed
        
        // Keep using the largest cable length until we can't anymore
        while remaining > lengths.last! + 1e-9 {
            result.append(lengths.last!)
            remaining -= lengths.last!
        }
        
        // Find the smallest length that's >= remaining
        for length in lengths {
            if length >= remaining - 1e-9 {
                result.append(length)
                break
            }
        }
        
        return result
    }
}