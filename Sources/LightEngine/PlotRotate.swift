import Foundation

public enum PlotRotate {
    /// points are [x, y]; positive degrees turn counter-clockwise.
    public static func rotated(_ points: [[Double]], degrees: Double, center: [Double]?) -> [[Double]] {
        // Handle empty input
        guard !points.isEmpty else {
            return points
        }
        
        // Determine the center point
        let centerX: Double
        let centerY: Double
        
        if let center = center, center.count >= 2 {
            centerX = center[0]
            centerY = center[1]
        } else {
            // Calculate the mean of valid x and y coordinates
            var validPoints: [[Double]] = []
            for point in points {
                if point.count >= 2 {
                    validPoints.append(point)
                }
            }
            
            // If no valid points, return input
            guard !validPoints.isEmpty else {
                return points
            }
            
            var sumX: Double = 0
            var sumY: Double = 0
            for point in validPoints {
                sumX += point[0]
                sumY += point[1]
            }
            
            centerX = sumX / Double(validPoints.count)
            centerY = sumY / Double(validPoints.count)
        }
        
        // Perform rotation
        let angle = degrees * .pi / 180
        let cosA = cos(angle)
        let sinA = sin(angle)
        
        var result: [[Double]] = []
        for point in points {
            if point.count < 2 {
                // Points with fewer than 2 values are returned unchanged
                result.append(point)
            } else {
                let dx = point[0] - centerX
                let dy = point[1] - centerY
                
                let newX = centerX + dx * cosA - dy * sinA
                let newY = centerY + dx * sinA + dy * cosA
                
                // Round to 6 decimals
                let roundedX = (newX * 1_000_000).rounded() / 1_000_000
                let roundedY = (newY * 1_000_000).rounded() / 1_000_000
                
                // Create new point with rounded coordinates and preserve other values
                var newPoint: [Double] = [roundedX, roundedY]
                for i in 2..<point.count {
                    newPoint.append(point[i])
                }
                result.append(newPoint)
            }
        }
        
        return result
    }
}