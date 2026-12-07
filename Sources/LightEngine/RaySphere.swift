import Foundation

public enum RaySphere {
    public static func hit(origin: [Double], direction: [Double], center: [Double], radius: Double) -> Double?
    {
        // Check array counts
        guard origin.count == 3, direction.count == 3, center.count == 3 else {
            return nil
        }
        
        // Check radius
        guard radius > 0 else {
            return nil
        }
        
        // Check direction length
        guard direction.count > 0 else {
            return nil
        }
        
        // Normalize direction
        let directionSquared = direction.map { $0 * $0 }
        let directionLength = sqrt(directionSquared.reduce(0, +))
        
        // If direction has zero length, return nil
        guard directionLength > 0 else {
            return nil
        }
        
        let d = direction.map { $0 / directionLength }
        
        // Calculate oc (origin - center)
        let oc = zip(origin, center).map { $0.0 - $0.1 }
        
        // Calculate b = dot(oc, d)
        let b = zip(oc, d).map { $0.0 * $0.1 }.reduce(0, +)
        
        // Calculate c = dot(oc, oc) - radius * radius
        let c = oc.map { $0 * $0 }.reduce(0, +) - radius * radius
        
        // Calculate discriminant
        let disc = b * b - c
        
        // If discriminant is negative, no intersection
        guard disc >= 0 else {
            return nil
        }
        
        // Calculate square root of discriminant
        let s = sqrt(disc)
        
        // Calculate t0 and t1
        let t0 = -b - s
        let t1 = -b + s
        
        // Return the closest positive intersection
        if t0 >= 0 {
            return t0
        } else if t1 >= 0 {
            return t1
        } else {
            return nil
        }
    }
}