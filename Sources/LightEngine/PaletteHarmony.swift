import Foundation

public enum PaletteHarmony {
    /// The color opposite on the hue wheel, as "#RRGGBB". nil when `hex` is not a color.
    public static func complement(_ hex: String) -> String? {
        return rotate(hex, by: 180)
    }

    /// Two neighbors, hue minus `degrees` then hue plus `degrees`. [] when `hex` is not a color.
    public static func analogous(_ hex: String, degrees: Double = 30) -> [String] {
        guard let low = rotate(hex, by: -degrees), let high = rotate(hex, by: degrees) else { return [] }
        return [low, high]
    }

    /// The two colors 120 and 240 degrees away, in that order. [] when `hex` is not a color.
    public static func triad(_ hex: String) -> [String] {
        guard let a = rotate(hex, by: 120), let b = rotate(hex, by: 240) else { return [] }
        return [a, b]
    }

    private static func rotate(_ hex: String, by degrees: Double) -> String? {
        guard let rgb = HexColorParse.parse(hex), rgb.count == 3 else { return nil }
        let r = Double(rgb[0]) / 255
        let g = Double(rgb[1]) / 255
        let b = Double(rgb[2]) / 255
        let hi = max(r, max(g, b))
        let lo = min(r, min(g, b))
        let l = (hi + lo) / 2
        let d = hi - lo
        if d == 0 { return HexColorParse.hex(rgb) }
        let s = d / (1 - abs(2 * l - 1))
        var h = 0.0
        if hi == r {
            h = 60 * ((g - b) / d).truncatingRemainder(dividingBy: 6)
        } else if hi == g {
            h = 60 * ((b - r) / d + 2)
        } else {
            h = 60 * ((r - g) / d + 4)
        }
        if h < 0 { h += 360 }
        var nh = (h + degrees).truncatingRemainder(dividingBy: 360)
        if nh < 0 { nh += 360 }
        let c = (1 - abs(2 * l - 1)) * s
        let hp = nh / 60
        let x = c * (1 - abs(hp.truncatingRemainder(dividingBy: 2) - 1))
        let m = l - c / 2
        var r1 = 0.0
        var g1 = 0.0
        var b1 = 0.0
        let sector = Int(hp.rounded(.down))
        switch sector {
        case 0: r1 = c; g1 = x; b1 = 0
        case 1: r1 = x; g1 = c; b1 = 0
        case 2: r1 = 0; g1 = c; b1 = x
        case 3: r1 = 0; g1 = x; b1 = c
        case 4: r1 = x; g1 = 0; b1 = c
        default: r1 = c; g1 = 0; b1 = x
        }
        let ro = Int(((r1 + m) * 255).rounded())
        let go = Int(((g1 + m) * 255).rounded())
        let bo = Int(((b1 + m) * 255).rounded())
        return HexColorParse.hex([ro, go, bo])
    }
}
