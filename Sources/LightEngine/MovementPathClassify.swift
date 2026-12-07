import Foundation

public enum MovementPathClassify {
    public static func classify(points: [[Double]]) -> String? {
        // Filter points with at least 2 elements
        let validPoints = points.filter { $0.count >= 2 }
        
        // If fewer than 3 valid points, return nil
        guard validPoints.count >= 3 else {
            return nil
        }
        
        // Extract pan and tilt values
        var panValues: [Double] = []
        var tiltValues: [Double] = []
        
        for point in validPoints {
            panValues.append(point[0])
            tiltValues.append(point[1])
        }
        
        // Calculate bounds
        let minX = panValues.min() ?? 0
        let maxX = panValues.max() ?? 0
        let minY = tiltValues.min() ?? 0
        let maxY = tiltValues.max() ?? 0
        
        let w = maxX - minX
        let h = maxY - minY
        
        // If width and height are both very small, return nil
        if w < 1e-9 && h < 1e-9 {
            return nil
        }
        
        // Check for sweep classifications
        if h <= 0.2 * w {
            return "movePanSweep"
        }
        
        if w <= 0.2 * h {
            return "moveTiltSweep"
        }
        
        // Calculate center
        let cX = (minX + maxX) / 2
        let cY = (minY + maxY) / 2
        
        // Calculate distances from center to each point
        var maxDistance: Double = 0
        var distances: [Double] = []
        
        for point in validPoints {
            let dist = sqrt(pow(point[0] - cX, 2) + pow(point[1] - cY, 2))
            distances.append(dist)
            if dist > maxDistance {
                maxDistance = dist
            }
        }
        
        // If any point is within 0.2 * far from center, it's a figure-8
        let threshold = 0.2 * maxDistance
        for dist in distances {
            if dist <= threshold {
                return "moveFigure8"
            }
        }
        
        // Otherwise it's a circle
        return "moveCircle"
    }
}