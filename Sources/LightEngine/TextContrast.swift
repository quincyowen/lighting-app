import Foundation

public enum TextContrast {
    /// WCAG relative luminance of an sRGB colour (components 0...1).
    public static func luminance(r: Double, g: Double, b: Double) -> Double {
        let linearR = r <= 0.04045 ? r / 12.92 : pow((r + 0.055) / 1.055, 2.4)
        let linearG = g <= 0.04045 ? g / 12.92 : pow((g + 0.055) / 1.055, 2.4)
        let linearB = b <= 0.04045 ? b / 12.92 : pow((b + 0.055) / 1.055, 2.4)
        
        return 0.2126 * linearR + 0.7152 * linearG + 0.0722 * linearB
    }
    
    /// WCAG contrast ratio between two luminances (order does not matter).
    public static func ratio(_ l1: Double, _ l2: Double) -> Double {
        let maxL = max(l1, l2)
        let minL = min(l1, l2)
        
        return (maxL + 0.05) / (minL + 0.05)
    }
    
    public static func prefersBlackText(r: Double, g: Double, b: Double) -> Bool {
        let l = luminance(r: r, g: g, b: b)
        return ratio(l, 0) >= ratio(1, l)
    }
}