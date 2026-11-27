import Foundation

public enum SelectDirection: Equatable { case left, right, up, down }

public enum SelectionTools {
    public static func typeAhead(_ prefix: String, ids: [String], shortNames: [String]) -> String?
    {
        let p = prefix.lowercased()
        if p.isEmpty { return nil }
        
        for i in 0..<min(ids.count, shortNames.count) {
            if shortNames[i].lowercased().hasPrefix(p) {
                return ids[i]
            }
        }
        return nil
    }
    
    public static func allOfType(_ type: String, fixtureTypes: [String: String]) -> [String]
    {
        let result = fixtureTypes.compactMap { id, fixtureType in
            fixtureType == type ? id : nil
        }
        return result.sorted()
    }
    
    public static func nearest(from id: String, direction: SelectDirection, positions: [String: [Double]]) -> String?
    {
        guard let o = positions[id], o.count >= 2 else { return nil }
        
        var candidates: [(id: String, distance: Double)] = []
        
        for (other, pos) in positions {
            if other == id || pos.count < 2 { continue }
            
            let dx = pos[0] - o[0]
            let dy = pos[1] - o[1]
            
            // Check if this position satisfies the direction constraint
            var isValid = false
            switch direction {
            case .right:
                isValid = dx > 0
            case .left:
                isValid = dx < 0
            case .down:
                isValid = dy > 0
            case .up:
                isValid = dy < 0
            }
            
            if isValid {
                let d = dx * dx + dy * dy
                candidates.append((other, d))
            }
        }
        
        if candidates.isEmpty { return nil }
        
        // Sort by distance first, then by id if distances are equal
        candidates.sort { candidate1, candidate2 in
            if candidate1.distance < candidate2.distance {
                return true
            } else if candidate1.distance > candidate2.distance {
                return false
            } else {
                return candidate1.id < candidate2.id
            }
        }
        
        return candidates[0].id
    }
}