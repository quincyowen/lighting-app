import Foundation

public enum PlotMirror {
    /// points are [x, y]. axis "x" flips x (left/right), "y" flips y.
    public static func mirrored(_ points: [[Double]], axis: String, about: Double?) -> [[Double]] {
        // Handle invalid axis
        guard axis == "x" || axis == "y" else {
            return points
        }
        
        // Filter out points with fewer than 2 values
        let validPoints = points.filter { $0.count >= 2 }
        
        // If no valid points, return input
        if validPoints.isEmpty {
            return points
        }
        
        // Calculate center point
        let center: Double
        if let about = about {
            center = about
        } else {
            let coordinates = validPoints.map { $0[axis == "x" ? 0 : 1] }
            let minCoord = coordinates.min()!
            let maxCoord = coordinates.max()!
            center = (minCoord + maxCoord) / 2
        }
        
        // Mirror points
        return points.map { point in
            if point.count < 2 {
                return point // Return unchanged for points with fewer than 2 values
            }
            
            var mirroredPoint = point
            if axis == "x" {
                mirroredPoint[0] = 2 * center - point[0]
            } else { // axis == "y"
                mirroredPoint[1] = 2 * center - point[1]
            }
            return mirroredPoint
        }
    }
    
    public static func rotation(_ degrees: Double, axis: String) -> Double {
        var result: Double
        
        switch axis {
        case "x":
            result = 180 - degrees
        case "y":
            result = -degrees
        default:
            result = degrees
        }
        
        // Normalize to 0..<360
        return result - 360 * floor(result / 360)
    }
}