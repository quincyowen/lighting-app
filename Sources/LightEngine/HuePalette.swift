import Foundation

public enum HuePalette {
    public static func normalize(_ hue: Double) -> Double {
        let normalized = hue.truncatingRemainder(dividingBy: 360)
        return normalized < 0 ? normalized + 360 : normalized
    }

    public static func complementary(_ hue: Double) -> Double {
        return normalize(hue + 180)
    }

    public static func triadic(_ hue: Double) -> [Double] {
        return [hue, normalize(hue + 120), normalize(hue + 240)]
    }

    public static func analogous(_ hue: Double, spread: Double = 30) -> [Double] {
        return [normalize(hue - spread), hue, normalize(hue + spread)]
    }

    public static func splitComplementary(_ hue: Double) -> [Double] {
        return [hue, normalize(hue + 150), normalize(hue + 210)]
    }
}
