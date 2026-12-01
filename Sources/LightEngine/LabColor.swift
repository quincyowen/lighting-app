import Foundation

public enum LabColor {
    /// rgb components 0...1 (sRGB). Returns [L, a, b]; [0, 0, 0] if rgb doesn't have 3 values.
    public static func lab(_ rgb: [Double]) -> [Double] {
        // Check if we have exactly 3 RGB values
        guard rgb.count == 3 else {
            return [0, 0, 0]
        }
        
        // Clamp each component to 0...1 and linearize
        let r = clamp(rgb[0])
        let g = clamp(rgb[1])
        let bValue = clamp(rgb[2])
        
        let rLinear = linearize(r)
        let gLinear = linearize(g)
        let bLinear = linearize(bValue)
        
        // Convert to XYZ using sRGB to XYZ matrix
        let x = 0.4124 * rLinear + 0.3576 * gLinear + 0.1805 * bLinear
        let y = 0.2126 * rLinear + 0.7152 * gLinear + 0.0722 * bLinear
        let z = 0.0193 * rLinear + 0.1192 * gLinear + 0.9505 * bLinear
        
        // Normalize by illuminant D65 white point
        let xNorm = x / 0.95047
        let yNorm = y / 1.0
        let zNorm = z / 1.08883
        
        // Apply Lab transformation
        let fX = f(xNorm)
        let fY = f(yNorm)
        let fZ = f(zNorm)
        
        let l = 116 * fY - 16
        let a = 500 * (fX - fY)
        let b = 200 * (fY - fZ)
        
        return [l, a, b]
    }
    
    public static func deltaE(_ rgb1: [Double], _ rgb2: [Double]) -> Double {
        let lab1 = lab(rgb1)
        let lab2 = lab(rgb2)
        
        let dL = lab1[0] - lab2[0]
        let da = lab1[1] - lab2[1]
        let db = lab1[2] - lab2[2]
        
        return sqrt(dL * dL + da * da + db * db)
    }
    
    // Helper function to clamp values between 0 and 1
    private static func clamp(_ value: Double) -> Double {
        return max(0, min(1, value))
    }
    
    // Helper function to linearize sRGB values
    private static func linearize(_ c: Double) -> Double {
        return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
    }
    
    // Helper function for Lab transformation
    private static func f(_ t: Double) -> Double {
        return t > 216/24389 ? cbrt(t) : (24389/27 * t + 16) / 116
    }
}