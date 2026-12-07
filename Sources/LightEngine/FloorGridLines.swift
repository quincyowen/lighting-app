import Foundation

public enum FloorGridLines {
    public static func lines(halfSize: Double, spacing: Double) -> [[Double]] {
        // Return empty array if inputs are not finite or <= 0
        guard halfSize > 0 && spacing > 0 && halfSize.isFinite && spacing.isFinite else {
            return []
        }
        
        // Calculate number of lines
        let n = Int((halfSize / spacing).rounded(.down))
        
        // Hard cap to prevent millions of lines
        if n > 100 {
            return []
        }
        
        var result: [[Double]] = []
        
        // Add vertical lines (running along z-axis)
        for i in -n...n {
            let v = Double(i) * spacing
            result.append([v, -halfSize, v, halfSize])
        }
        
        // Add horizontal lines (running along x-axis)
        for i in -n...n {
            let v = Double(i) * spacing
            result.append([-halfSize, v, halfSize, v])
        }
        
        return result
    }
}