import Foundation

public enum MarkerNav {
    public static func next(_ markers: [Double], after time: Double) -> Double? {
        let sortedMarkers = markers.sorted()
        for marker in sortedMarkers {
            if marker > time + 1e-9 {
                return marker
            }
        }
        return nil
    }
    
    /// Like a media player: within `grace` seconds after a marker, go to the one before it.
    public static func previous(_ markers: [Double], before time: Double, grace: Double) -> Double? {
        let sortedMarkers = markers.sorted()
        let g = max(0, grace)
        for marker in sortedMarkers.reversed() {
            if marker < time - g - 1e-9 {
                return marker
            }
        }
        return nil
    }
    
    public static func snap(_ time: Double, markers: [Double], tolerance: Double) -> Double {
        let sortedMarkers = markers.sorted()
        var bestMarker: Double?
        var bestDistance = tolerance + 1
        
        for marker in sortedMarkers {
            let distance = abs(marker - time)
            if distance <= tolerance && distance < bestDistance {
                bestDistance = distance
                bestMarker = marker
            } else if distance <= tolerance && distance == bestDistance && bestMarker != nil {
                // For ties, choose the smaller marker
                if marker < bestMarker! {
                    bestMarker = marker
                }
            }
        }
        
        return bestMarker ?? time
    }
}