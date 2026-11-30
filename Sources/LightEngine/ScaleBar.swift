import Foundation

public enum ScaleBar {
    /// Largest 1, 2 or 5 × 10^k metres that is <= maxMeters.
    public static func nice(_ maxMeters: Double) -> Double {
        if maxMeters <= 0 {
            return 0
        }
        
        let e = Int(floor(log10(maxMeters)))
        let base = pow(10, Double(e))
        
        // Try factors 5, 2, 1 in that order
        for factor in [5, 2, 1] {
            let value = Double(factor) * base
            if value <= maxMeters * (1 + 1e-9) {
                return value
            }
        }
        
        return 0 // This should never be reached
    }
    
    /// [meters, pixels] for a bar no wider than maxPixels.
    public static func bar(pixelsPerMeter: Double, maxPixels: Double) -> [Double] {
        if pixelsPerMeter <= 0 || maxPixels <= 0 {
            return [0, 0]
        }
        
        let meters = nice(maxPixels / pixelsPerMeter)
        return [meters, meters * pixelsPerMeter]
    }
    
    public static func label(_ meters: Double) -> String {
        if meters >= 1 {
            return "\(Int(meters.rounded())) m"
        } else if meters >= 0.01 {
            return "\(Int((meters * 100).rounded())) cm"
        } else {
            return "\(Int((meters * 1000).rounded())) mm"
        }
    }
}