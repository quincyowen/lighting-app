import Foundation

public enum OverlapPairs {
    /// points: fixture name → [x, y]. Returns [a, b] pairs with a < b.
    public static func pairs(_ points: [String: [Double]], minDistance: Double) -> [[String]] {
        var result: [[String]] = []
        
        // Filter out points with fewer than 2 values
        let validPoints = points.filter { $0.value.count >= 2 }
        
        // Get all fixture names and sort them
        let fixtureNames = validPoints.keys.sorted()
        
        // Check each pair of fixtures
        for i in 0..<fixtureNames.count {
            let nameA = fixtureNames[i]
            let pointA = validPoints[nameA]!
            
            for j in (i + 1)..<fixtureNames.count {
                let nameB = fixtureNames[j]
                let pointB = validPoints[nameB]!
                
                // Calculate Euclidean distance
                let dx = pointA[0] - pointB[0]
                let dy = pointA[1] - pointB[1]
                let distance = sqrt(dx * dx + dy * dy)
                
                // If distance is less than minimum, add to results
                if distance < minDistance {
                    result.append([nameA, nameB])
                }
            }
        }
        
        return result
    }
}