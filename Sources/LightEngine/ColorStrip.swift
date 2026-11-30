import Foundation

public enum ColorStrip {
    /// Pick existing step colours for count swatches.
    public static func stepped(_ colors: [String], count: Int) -> [String] {
        guard count > 0 && !colors.isEmpty else {
            return []
        }
        
        let n = colors.count
        return (0..<count).map { i in
            let index = min(n - 1, (i * n) / count)
            return colors[index]
        }
    }
    
    /// Blend between step colours for count swatches, "#RRGGBB" uppercase.
    public static func blended(_ colors: [String], count: Int) -> [String] {
        guard count > 0 && !colors.isEmpty else {
            return []
        }
        
        let n = colors.count
        return (0..<count).map { i in
            let p: Double
            if count == 1 {
                p = 0
            } else {
                p = Double(i) * Double(n - 1) / Double(count - 1)
            }
            
            let a = Int(floor(p))
            let bIndex = min(a + 1, n - 1)
            let f = p - Double(a)
            
            // Parse colors
            func parseColor(_ color: String) -> (r: Int, g: Int, b: Int) {
                let hex = color.replacingOccurrences(of: "#", with: "")
                guard hex.count == 6 else { return (0, 0, 0) }
                
                let r = Int(hex.prefix(2), radix: 16) ?? 0
                let g = Int(hex.dropFirst(2).prefix(2), radix: 16) ?? 0
                let b = Int(hex.dropFirst(4), radix: 16) ?? 0
                
                return (r, g, b)
            }
            
            let ca = parseColor(colors[a])
            let cb = parseColor(colors[bIndex])
            
            let r = Int((Double(ca.r) + (Double(cb.r) - Double(ca.r)) * f).rounded())
            let g = Int((Double(ca.g) + (Double(cb.g) - Double(ca.g)) * f).rounded())
            let b = Int((Double(ca.b) + (Double(cb.b) - Double(ca.b)) * f).rounded())
            
            // Clamp values to 0...255
            let clampedR = max(0, min(255, r))
            let clampedG = max(0, min(255, g))
            let clampedB = max(0, min(255, b))
            
            return String(format: "#%02X%02X%02X", clampedR, clampedG, clampedB)
        }
    }
}