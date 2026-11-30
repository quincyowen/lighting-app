import Foundation

public enum HueSpread {
    /// Hues in degrees, 0..<360, for `count` fixtures from start to end.
    public static func hues(count: Int, start: Double, end: Double, longWay: Bool) -> [Double] {
        // Handle edge cases
        if count <= 0 {
            return []
        }
        if count == 1 {
            return [normalize(start)]
        }
        
        // Calculate delta and normalize it
        var delta = normalize(end - start)
        
        // Adjust delta based on longWay parameter
        if !longWay {
            // Short way: if delta > 180, go the other direction
            if delta > 180 {
                delta -= 360
            }
        } else {
            // Long way: if delta == 0, go full circle; otherwise, go the long way
            if delta == 0 {
                delta = 360
            } else if delta <= 180 {
                delta -= 360
            }
        }
        
        // Generate hues
        var result: [Double] = []
        for i in 0..<count {
            let hue = normalize(start + delta * Double(i) / Double(count - 1))
            result.append(hue)
        }
        
        return result
    }
    
    private static func normalize(_ h: Double) -> Double {
        return h - 360 * floor(h / 360)
    }
}