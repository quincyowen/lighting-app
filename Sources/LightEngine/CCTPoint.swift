import Foundation

public enum CCTPoint {
    /// [x, y] rounded to 4 decimals.
    public static func xy(kelvin: Double) -> [Double] {
        let t = clamp(kelvin, 1667...25000)
        
        let x: Double
        if t <= 4000 {
            x = -0.2661239e9 / (t * t * t) - 0.2343589e6 / (t * t) + 0.8776956e3 / t + 0.179910
        } else {
            x = -3.0258469e9 / (t * t * t) + 2.1070379e6 / (t * t) + 0.2226347e3 / t + 0.240390
        }
        
        let y: Double
        if t <= 2222 {
            y = -1.1063814 * x * x * x - 1.34811020 * x * x + 2.18555832 * x - 0.20219683
        } else if t <= 4000 {
            y = -0.9549476 * x * x * x - 1.37418593 * x * x + 2.09137015 * x - 0.16748867
        } else {
            y = 3.0817580 * x * x * x - 5.87338670 * x * x + 3.75112997 * x - 0.37001483
        }
        
        return [(x * 10000).rounded() / 10000, (y * 10000).rounded() / 10000]
    }
    
    /// Kelvin (multiple of 10 in 1670...25000) whose locus point is closest to (x, y).
    public static func nearestKelvin(x: Double, y: Double) -> Int {
        var minDistance = Double.infinity
        var result = 1670
        
        for k in stride(from: 1670, through: 25000, by: 10) {
            // Calculate the unrounded x,y values for distance calculation
            let t = clamp(Double(k), 1667...25000)
            
            let xUnrounded: Double
            if t <= 4000 {
                xUnrounded = -0.2661239e9 / (t * t * t) - 0.2343589e6 / (t * t) + 0.8776956e3 / t + 0.179910
            } else {
                xUnrounded = -3.0258469e9 / (t * t * t) + 2.1070379e6 / (t * t) + 0.2226347e3 / t + 0.240390
            }
            
            let yUnrounded: Double
            if t <= 2222 {
                yUnrounded = -1.1063814 * xUnrounded * xUnrounded * xUnrounded - 1.34811020 * xUnrounded * xUnrounded + 2.18555832 * xUnrounded - 0.20219683
            } else if t <= 4000 {
                yUnrounded = -0.9549476 * xUnrounded * xUnrounded * xUnrounded - 1.37418593 * xUnrounded * xUnrounded + 2.09137015 * xUnrounded - 0.16748867
            } else {
                yUnrounded = 3.0817580 * xUnrounded * xUnrounded * xUnrounded - 5.87338670 * xUnrounded * xUnrounded + 3.75112997 * xUnrounded - 0.37001483
            }
            
            let dx = xUnrounded - x
            let dy = yUnrounded - y
            let distance = dx * dx + dy * dy
            
            if distance < minDistance {
                minDistance = distance
                result = k
            }
        }
        
        return result
    }
    
    private static func clamp(_ value: Double, _ range: ClosedRange<Double>) -> Double {
        return max(range.lowerBound, min(range.upperBound, value))
    }
}