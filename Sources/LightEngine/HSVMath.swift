import Foundation

public enum HSVMath {
    public static func toHSV(r: Double, g: Double, b: Double) -> (h: Double, s: Double, v: Double) {
        let r = max(0, min(1, r))
        let g = max(0, min(1, g))
        let b = max(0, min(1, b))
        
        let mx = max(r, g, b)
        let mn = min(r, g, b)
        let d = mx - mn
        
        let v = mx
        let s = mx == 0 ? 0 : d / mx
        
        var h: Double
        if d == 0 {
            h = 0
        } else if mx == r {
            h = 60 * ((g - b) / d)
            if h < 0 {
                h += 360
            }
        } else if mx == g {
            h = 60 * ((b - r) / d + 2)
        } else { // mx == b
            h = 60 * ((r - g) / d + 4)
        }
        
        return (h: h, s: s, v: v)
    }
    
    public static func toRGB(h: Double, s: Double, v: Double) -> (r: Double, g: Double, b: Double) {
        let hWrapped = h.truncatingRemainder(dividingBy: 360)
        let hFinal = hWrapped < 0 ? hWrapped + 360 : hWrapped
        let s = max(0, min(1, s))
        let v = max(0, min(1, v))
        
        let c = v * s
        let x = c * (1 - abs((hFinal / 60).truncatingRemainder(dividingBy: 2) - 1))
        let m = v - c
        
        let sector = Int(hFinal / 60)
        let (r, g, b): (Double, Double, Double)
        
        switch sector {
        case 0:
            r = c; g = x; b = 0
        case 1:
            r = x; g = c; b = 0
        case 2:
            r = 0; g = c; b = x
        case 3:
            r = 0; g = x; b = c
        case 4:
            r = x; g = 0; b = c
        case 5:
            r = c; g = 0; b = x
        default:
            r = 0; g = 0; b = 0
        }
        
        return (r: r + m, g: g + m, b: b + m)
    }
}