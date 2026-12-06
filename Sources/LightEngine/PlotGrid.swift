import Foundation

public enum PlotGrid {
    public static func snap(_ value: Double, spacing: Double) -> Double {
        if spacing <= 0 {
            return value
        }
        return (value / spacing).rounded() * spacing
    }
    
    /// Grid line coordinates between from and to (either order), ascending.
    public static func lines(from: Double, to: Double, spacing: Double) -> [Double] {
        if !(spacing > 0) || !spacing.isFinite || !from.isFinite || !to.isFinite {
            return []
        }
        
        let lo = min(from, to)
        let hi = max(from, to)
        
        var result: [Double] = []
        let startK = Int(ceil(lo / spacing))
        let endK = Int(floor(hi / spacing))
        
        // Ensure we don't create an invalid range
        if startK > endK {
            return []
        }
        
        for k in startK...endK {
            let line = Double(k) * spacing
            result.append(line)
            
            // Stop after 10_000 lines
            if result.count >= 10_000 {
                break
            }
        }
        
        return result
    }
    
    public static func isMajor(_ value: Double, spacing: Double, every: Int) -> Bool {
        if spacing <= 0 || every <= 0 {
            return false
        }
        
        let k = Int((value / spacing).rounded())
        return k % every == 0
    }
}