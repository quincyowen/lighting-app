import Foundation

public enum PanTiltFlip {
    /// Degrees relative to centre; pan within ±panRange/2, tilt within ±tiltRange/2.
    public static func equivalents(pan: Double, tilt: Double, panRange: Double, tiltRange: Double) -> [[Double]] {
        var candidates: [[Double]] = []
        
        // Generate candidates for k in -2...2
        for k in -2...2 {
            let candidate1 = [pan + 360 * Double(k), tilt]
            let candidate2 = [pan + 180 + 360 * Double(k), -tilt]
            
            // Check if candidates are within range
            let panHalfRange = panRange / 2
            let tiltHalfRange = tiltRange / 2
            
            if abs(candidate1[0]) <= panHalfRange + 1e-9 && abs(candidate1[1]) <= tiltHalfRange + 1e-9 {
                candidates.append(candidate1)
            }
            if abs(candidate2[0]) <= panHalfRange + 1e-9 && abs(candidate2[1]) <= tiltHalfRange + 1e-9 {
                candidates.append(candidate2)
            }
        }
        
        // Remove duplicates and sort
        var uniqueCandidates: [[Double]] = []
        for candidate in candidates {
            let isDuplicate = uniqueCandidates.contains { existing in
                abs(existing[0] - candidate[0]) < 1e-9 && abs(existing[1] - candidate[1]) < 1e-9
            }
            
            if !isDuplicate {
                uniqueCandidates.append(candidate)
            }
        }
        
        // Sort by pan, then tilt
        uniqueCandidates.sort { first, second in
            if abs(first[0] - second[0]) < 1e-9 {
                return first[1] < second[1]
            }
            return first[0] < second[0]
        }
        
        return uniqueCandidates
    }
    
    public static func flip(pan: Double, tilt: Double, panRange: Double, tiltRange: Double) -> [Double]? {
        let list = equivalents(pan: pan, tilt: tilt, panRange: panRange, tiltRange: tiltRange)
        
        // Fewer than 2 → nil
        if list.count < 2 {
            return nil
        }
        
        // Find the current position in the list
        for (index, entry) in list.enumerated() {
            if abs(entry[0] - pan) < 1e-9 && abs(entry[1] - tilt) < 1e-9 {
                // Return the next entry (wrapping to first if needed)
                let nextIndex = (index + 1) % list.count
                return list[nextIndex]
            }
        }
        
        // If current position not found, return the first entry
        return list[0]
    }
}