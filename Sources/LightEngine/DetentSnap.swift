import Foundation

public enum DetentSnap {
    public static func snap(_ value: Double, detents: [Double], tolerance: Double) -> Double {
        // If detents is empty, return the value unchanged
        guard !detents.isEmpty else {
            return value
        }
        
        var closestDetent = detents[0]
        var minDistance = abs(detents[0] - value)
        
        // Find the detent with the smallest distance
        for detent in detents {
            let distance = abs(detent - value)
            if distance < minDistance || (distance == minDistance && detent < closestDetent) {
                minDistance = distance
                closestDetent = detent
            }
        }
        
        // Return the closest detent only if it's within tolerance
        return minDistance <= tolerance ? closestDetent : value
    }
}