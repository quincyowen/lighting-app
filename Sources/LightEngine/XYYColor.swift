import Foundation

public enum XYYColor {
    public static func hex(x: Double, y: Double, Y: Double) -> String {
        if y <= 0 {
            return "#000000"
        }
        
        let X = x * Y / y
        let Z = (1 - x - y) * Y / y
        
        // Linear sRGB conversion
        var r = 3.2406 * X - 1.5372 * Y - 0.4986 * Z
        var g = -0.9689 * X + 1.8758 * Y + 0.0415 * Z
        var b = 0.0557 * X - 0.2040 * Y + 1.0570 * Z
        
        // Handle out-of-gamut colors by scaling
        let maxRGB = max(r, g, b)
        if maxRGB > 1 {
            r /= maxRGB
            g /= maxRGB
            b /= maxRGB
        }
        
        // Clamp to [0, 1]
        r = max(0, min(1, r))
        g = max(0, min(1, g))
        b = max(0, min(1, b))
        
        // Gamma correction
        func gamma(_ c: Double) -> Double {
            return c <= 0.0031308 ? 12.92 * c : 1.055 * pow(c, 1.0 / 2.4) - 0.055
        }
        
        r = gamma(r)
        g = gamma(g)
        b = gamma(b)
        
        // Convert to hex
        let rInt = Int((r * 255).rounded())
        let gInt = Int((g * 255).rounded())
        let bInt = Int((b * 255).rounded())
        
        return String(format: "#%02X%02X%02X", rInt, gInt, bInt)
    }
}