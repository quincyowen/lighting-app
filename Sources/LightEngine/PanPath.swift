import Foundation

public enum PanPath {
    /// Angles in 0...range (degrees) pointing the same way as `angle`, ascending.
    public static func equivalents(_ angle: Double, range: Double) -> [Double] {
        // Handle invalid range
        guard range > 0 else {
            return []
        }
        
        // Normalize angle to base 0-360
        let base = angle - 360 * floor(angle / 360)
        
        var result: [Double] = []
        var candidate = base
        
        // Add candidates while they are within range
        while candidate <= range + 1e-9 {
            result.append(candidate)
            candidate += 360
        }
        
        return result
    }
    
    /// Equivalent of `target` closest to `current`; ties → the lower angle. nil if none.
    public static func nearest(target: Double, current: Double, range: Double) -> Double? {
        let candidates = equivalents(target, range: range)
        
        // No candidates means no solution
        guard !candidates.isEmpty else {
            return nil
        }
        
        var bestCandidate: Double?
        var bestDistance = Double.infinity
        
        for candidate in candidates {
            let distance = abs(candidate - current)
            
            // Update if this is closer, or if it's the same distance but a lower angle
            if distance < bestDistance || (distance == bestDistance && (bestCandidate == nil || candidate < bestCandidate!)) {
                bestDistance = distance
                bestCandidate = candidate
            }
        }
        
        return bestCandidate
    }
}