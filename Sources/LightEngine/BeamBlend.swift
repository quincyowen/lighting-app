import Foundation

public enum BeamBlend {
    /// Additive mix: per channel, the sum of color * intensity over all beams, clamped to 1. Returns [r, g, b].
    public static func mix(colors: [[Double]], intensities: [Double]) -> [Double] {
        var result = [0.0, 0.0, 0.0]
        
        let count = min(colors.count, intensities.count)
        for i in 0..<count {
            // Skip colors that don't have exactly 3 numbers
            guard colors[i].count == 3 else { continue }
            
            let intensity = max(0, min(1, intensities[i])) // Clamp intensity to 0...1
            
            for c in 0..<3 {
                result[c] += colors[i][c] * intensity
            }
        }
        
        // Clamp result to 0...1
        return result.map { min(1, max(0, $0)) }
    }
    
    public static func alpha(intensity: Double, gamma: Double = 2.2, maxAlpha: Double = 0.6) -> Double {
        let i = max(0, min(1, intensity)) // Clamp intensity to 0...1
        
        if gamma <= 0 {
            return i * maxAlpha
        } else {
            return pow(i, 1 / gamma) * maxAlpha
        }
    }
}