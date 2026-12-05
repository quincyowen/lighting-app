import Foundation

public enum PaletteStage {
    /// Stage-ready "#RRGGBB" colors from slide palette hex colors.
    public static func boost(_ hexes: [String], minSaturation: Double = 0.6) -> [String] {
        var valid: [[Int]] = []
        for hex in hexes {
            if let rgb = HexColorParse.parse(hex) { valid.append(rgb) }
        }
        if valid.isEmpty { return [] }
        var out: [String] = []
        var sawColor = false
        for rgb in valid {
            let r = Double(rgb[0]) / 255
            let g = Double(rgb[1]) / 255
            let b = Double(rgb[2]) / 255
            let mx = max(r, max(g, b))
            let mn = min(r, min(g, b))
            let s = mx == 0 ? 0 : (mx - mn) / mx
            if s < 0.15 { continue }
            sawColor = true
            var h = 0.0
            if mx == mn {
                h = 0
            } else if mx == r {
                h = 60 * ((g - b) / (mx - mn))
                if h < 0 { h += 360 }
            } else if mx == g {
                h = 60 * ((b - r) / (mx - mn) + 2)
            } else {
                h = 60 * ((r - g) / (mx - mn) + 4)
            }
            let c = max(s, minSaturation)
            let x = c * (1 - abs((h / 60).truncatingRemainder(dividingBy: 2) - 1))
            let m = 1 - c
            var rgb1 = [c, 0, x]
            if h < 60 { rgb1 = [c, x, 0] } else if h < 120 { rgb1 = [x, c, 0] } else if h < 180 { rgb1 = [0, c, x] } else if h < 240 { rgb1 = [0, x, c] } else if h < 300 { rgb1 = [x, 0, c] }
            let hex = HexColorParse.hex([Int(((rgb1[0] + m) * 255).rounded()), Int(((rgb1[1] + m) * 255).rounded()), Int(((rgb1[2] + m) * 255).rounded())])
            if !out.contains(hex) { out.append(hex) }
        }
        return sawColor ? out : ["#FFFFFF"]
    }
}
