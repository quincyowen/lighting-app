import Foundation

public enum ColorGradient {
    public static func sample(stops: [[Double]], t: Double) -> [Double] {
        // Filter out stops with fewer than 4 values
        let validStops = stops.filter { $0.count >= 4 }
        
        // If no valid stops, return black
        guard !validStops.isEmpty else {
            return [0, 0, 0]
        }
        
        // Sort stops by position (stable sort to maintain input order on ties)
        let sortedStops = validStops.sorted { stop1, stop2 in
            stop1[0] < stop2[0]
        }
        
        // If t is less than or equal to first position, return first stop's color
        if t <= sortedStops[0][0] {
            return [sortedStops[0][1], sortedStops[0][2], sortedStops[0][3]]
        }
        
        // If t is greater than or equal to last position, return last stop's color
        let lastStop = sortedStops[sortedStops.count - 1]
        if t >= lastStop[0] {
            return [lastStop[1], lastStop[2], lastStop[3]]
        }
        
        // Find the appropriate segment
        for i in 0..<sortedStops.count - 1 {
            let currentStop = sortedStops[i]
            let nextStop = sortedStops[i + 1]
            
            if currentStop[0] <= t && t <= nextStop[0] {
                let span = nextStop[0] - currentStop[0]
                let f = span <= 0 ? 0 : (t - currentStop[0]) / span
                
                let r = currentStop[1] + (nextStop[1] - currentStop[1]) * f
                let g = currentStop[2] + (nextStop[2] - currentStop[2]) * f
                let b = currentStop[3] + (nextStop[3] - currentStop[3]) * f
                
                return [r, g, b]
            }
        }
        
        // This should never be reached if the logic above is correct
        return [0, 0, 0]
    }
}