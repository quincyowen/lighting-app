import Foundation

public enum RayPick {
    public static func distance(point: [Double], origin: [Double], direction: [Double]) -> Double? {
        // Check if vectors have exactly 3 components
        guard point.count == 3, origin.count == 3, direction.count == 3 else {
            return nil
        }
        
        // Calculate direction length
        let directionLength = sqrt(direction[0] * direction[0] + direction[1] * direction[1] + direction[2] * direction[2])
        
        // If direction is zero, return nil
        guard directionLength > 0 else {
            return nil
        }
        
        // Normalize direction
        let dir = [direction[0] / directionLength, direction[1] / directionLength, direction[2] / directionLength]
        
        // Calculate vector from origin to point
        let v = [point[0] - origin[0], point[1] - origin[1], point[2] - origin[2]]
        
        // Calculate dot product of v and dir
        let t = v[0] * dir[0] + v[1] * dir[1] + v[2] * dir[2]
        
        if t < 0 {
            // Point is behind the ray start, return distance to origin
            return sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2])
        } else {
            // Calculate closest point on ray to the given point
            let closestPoint = [v[0] - t * dir[0], v[1] - t * dir[1], v[2] - t * dir[2]]
            
            // Return distance from point to closest point on ray
            return sqrt(closestPoint[0] * closestPoint[0] + closestPoint[1] * closestPoint[1] + closestPoint[2] * closestPoint[2])
        }
    }
    
    public static func pick(points: [[Double]], origin: [Double], direction: [Double], radius: Double) -> Int? {
        // Check if origin and direction have exactly 3 components
        guard origin.count == 3, direction.count == 3 else {
            return nil
        }
        
        // Calculate direction length
        let directionLength = sqrt(direction[0] * direction[0] + direction[1] * direction[1] + direction[2] * direction[2])
        
        // If direction is zero, return nil
        guard directionLength > 0 else {
            return nil
        }
        
        // Normalize direction
        let dir = [direction[0] / directionLength, direction[1] / directionLength, direction[2] / directionLength]
        
        var bestIndex: Int?
        var bestDistance = Double.infinity
        var bestT = Double.infinity
        
        for (index, point) in points.enumerated() {
            // Skip points that don't have exactly 3 components
            guard point.count == 3 else {
                continue
            }
            
            // Calculate vector from origin to point
            let v = [point[0] - origin[0], point[1] - origin[1], point[2] - origin[2]]
            
            // Calculate dot product of v and dir
            let t = v[0] * dir[0] + v[1] * dir[1] + v[2] * dir[2]
            
            // Skip points behind the ray start
            guard t >= 0 else {
                continue
            }
            
            // Calculate distance to ray
            let distance = RayPick.distance(point: point, origin: origin, direction: direction)
            
            // Skip points outside the radius
            guard let dist = distance, dist <= radius else {
                continue
            }
            
            // Update best match if this point is better
            if dist < bestDistance || (dist == bestDistance && t < bestT) || (dist == bestDistance && t == bestT && (bestIndex == nil || index < bestIndex!)) {
                bestDistance = dist
                bestT = t
                bestIndex = index
            }
        }
        
        return bestIndex
    }
}