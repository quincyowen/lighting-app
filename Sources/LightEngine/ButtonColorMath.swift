public enum ButtonColorMath {
    /// values: fixture id → attribute name → value 0...1. Returns a 6-digit lowercase hex like "ff8000", or nil when the cue has no color.
    public static func automaticColor(_ values: [String: [String: Double]]) -> String? {
        var redSum = 0.0
        var greenSum = 0.0
        var blueSum = 0.0
        var fixtureCount = 0
        
        for fixtureValues in values.values {
            let red = fixtureValues["red"] ?? 0
            let green = fixtureValues["green"] ?? 0
            let blue = fixtureValues["blue"] ?? 0
            
            // Only count fixtures that have at least one of red, green, or blue
            if red > 0 || green > 0 || blue > 0 {
                redSum += red
                greenSum += green
                blueSum += blue
                fixtureCount += 1
            }
        }
        
        // If no fixtures with color channels, return nil
        guard fixtureCount > 0 else {
            return nil
        }
        
        // Calculate averages
        let avgRed = redSum / Double(fixtureCount)
        let avgGreen = greenSum / Double(fixtureCount)
        let avgBlue = blueSum / Double(fixtureCount)
        
        // If the largest average is 0, return nil
        let maxAvg = max(avgRed, avgGreen, avgBlue)
        guard maxAvg > 0 else {
            return nil
        }
        
        // Scale so the largest channel becomes 1
        let scaledRed = avgRed / maxAvg
        let scaledGreen = avgGreen / maxAvg
        let scaledBlue = avgBlue / maxAvg
        
        // Convert to integers and format as hex
        let r = Int((scaledRed * 255).rounded())
        let g = Int((scaledGreen * 255).rounded())
        let b = Int((scaledBlue * 255).rounded())
        
        return String(format: "%02x%02x%02x", r, g, b)
    }
}