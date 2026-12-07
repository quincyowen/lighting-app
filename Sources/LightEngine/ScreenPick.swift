import Foundation

public enum ScreenPick {
    public static func nearest(screen: [ScreenPos?], x: Double, y: Double, maxDistance: Double) -> Int?
    {
        var bestIndex: Int?
        var bestDistance = Double.greatestFiniteMagnitude
        var bestDepth = Double.greatestFiniteMagnitude
        
        for (index, pos) in screen.enumerated() {
            guard let p = pos, p.depth > 0 else { continue }
            
            let dx = p.x - x
            let dy = p.y - y
            let distance = sqrt(dx * dx + dy * dy)
            
            if distance > maxDistance { continue }
            
            // Check if this is closer than the current best
            if distance < bestDistance {
                bestIndex = index
                bestDistance = distance
                bestDepth = p.depth
            } else if abs(distance - bestDistance) < 1e-9 {
                // If distances are equal, check depth
                if p.depth < bestDepth {
                    bestIndex = index
                    bestDepth = p.depth
                } else if p.depth == bestDepth && bestIndex != nil && index < bestIndex! {
                    // If depths are also equal, prefer lower index
                    bestIndex = index
                }
            }
        }
        
        return bestIndex
    }
}