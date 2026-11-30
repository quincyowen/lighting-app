import Foundation

public enum HueFade {
    private static func rgb(_ s: String) -> [Double] {
        var hex = s
        if hex.hasPrefix("#") { hex.removeFirst() }
        guard hex.count == 6, let n = Int(hex, radix: 16) else { return [0, 0, 0] }
        return [Double((n >> 16) & 255) / 255, Double((n >> 8) & 255) / 255, Double(n & 255) / 255]
    }
    private static func hsv(_ c: [Double]) -> [Double] {
        let r = c[0], g = c[1], b = c[2]
        let mx = max(r, g, b), mn = min(r, g, b), d = mx - mn
        var h = 0.0
        if d > 0 {
            if mx == r { h = 60 * ((g - b) / d); if h < 0 { h += 360 } }
            else if mx == g { h = 60 * ((b - r) / d + 2) }
            else { h = 60 * ((r - g) / d + 4) }
        }
        return [h, mx == 0 ? 0 : d / mx, mx]
    }
    public static func blend(_ from: String, _ to: String, t: Double) -> String {
        let f = min(1, max(0, t))
        var a = hsv(rgb(from)), b = hsv(rgb(to))
        if a[1] == 0 { a[0] = b[0] }
        if b[1] == 0 { b[0] = a[0] }
        let raw = b[0] - a[0]
        let delta = raw - 360 * floor((raw + 180) / 360)
        var h = a[0] + delta * f
        h = h - 360 * floor(h / 360)
        let s = a[1] + (b[1] - a[1]) * f
        let v = a[2] + (b[2] - a[2]) * f
        let c = v * s
        let hp = h / 60
        let x = c * (1 - abs(hp - 2 * floor(hp / 2) - 1))
        let m = v - c
        let p: [Double]
        if hp < 1 { p = [c, x, 0] } else if hp < 2 { p = [x, c, 0] } else if hp < 3 { p = [0, c, x] }
        else if hp < 4 { p = [0, x, c] } else if hp < 5 { p = [x, 0, c] } else { p = [c, 0, x] }
        let ch = p.map { Int((($0 + m) * 255).rounded()) }
        return String(format: "#%02X%02X%02X", ch[0], ch[1], ch[2])
    }
}
