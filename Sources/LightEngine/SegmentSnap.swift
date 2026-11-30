import Foundation

public enum SegmentSnap {
    /// segment is [x1, y1, x2, y2]; point is [x, y].
    public static func project(_ point: [Double], onto segment: [Double]) -> [Double] {
        // Check if point and segment are valid
        guard point.count >= 2 else { return point }
        guard segment.count == 4 else { return point }
        
        let px = point[0]
        let py = point[1]
        let x1 = segment[0]
        let y1 = segment[1]
        let x2 = segment[2]
        let y2 = segment[3]
        
        let dx = x2 - x1
        let dy = y2 - y1
        let len2 = dx * dx + dy * dy
        
        // If the segment is a point, return that point
        if len2 == 0 {
            return [x1, y1]
        }
        
        // Calculate the projection parameter t and clamp it to [0, 1]
        let t = max(0, min(1, ((px - x1) * dx + (py - y1) * dy) / len2))
        
        // Return the projected point
        return [x1 + t * dx, y1 + t * dy]
    }
    
    public static func nearest(_ point: [Double], segments: [[Double]], radius: Double) -> Int? {
        // Check if point is valid
        guard point.count >= 2 else { return nil }
        
        var minDistance = Double.infinity
        var nearestIndex: Int?
        
        for (index, segment) in segments.enumerated() {
            // Skip invalid segments
            guard segment.count == 4 else { continue }
            
            // Get the projection of the point onto this segment
            let projectedPoint = project(point, onto: segment)
            
            // Calculate distance from original point to projected point
            let dx = point[0] - projectedPoint[0]
            let dy = point[1] - projectedPoint[1]
            let distance = sqrt(dx * dx + dy * dy)
            
            // Update nearest if this is closer or if it's the first segment
            if distance < minDistance {
                minDistance = distance
                nearestIndex = index
            }
        }
        
        // Return the index only if the minimum distance is within the radius
        return (minDistance <= radius) ? nearestIndex : nil
    }
    
    public static func snap(_ point: [Double], segments: [[Double]], radius: Double) -> [Double]? {
        // Get the nearest segment
        guard let nearestSegmentIndex = nearest(point, segments: segments, radius: radius) else {
            return nil
        }
        
        // Project the point onto the nearest segment and return the result
        return project(point, onto: segments[nearestSegmentIndex])
    }
}