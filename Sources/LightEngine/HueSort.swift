import Foundation

public enum HueSort {
    public static func sorted(_ colors: [String]) -> [String] {
        var greys: [(color: String, v: Double)] = []
        var hues: [(color: String, h: Double, v: Double)] = []
        var unparseable: [String] = []
        
        for color in colors {
            let rgb = parseHex(color)
            if let (r, g, b) = rgb {
                let mx = max(r, g, b)
                let mn = min(r, g, b)
                let v = mx
                let s = mx == 0 ? 0 : (mx - mn) / mx
                
                if s < 0.1 {
                    greys.append((color, v))
                } else {
                    let h = hue(from: r, g: g, b: b)
                    hues.append((color, h, v))
                }
            } else {
                unparseable.append(color)
            }
        }
        
        // Sort greys by brightness ascending
        greys.sort { $0.v < $1.v }
        
        // Sort hues by hue ascending, then by brightness descending for ties
        hues.sort { hue1, hue2 in
            if hue1.h != hue2.h {
                return hue1.h < hue2.h
            } else {
                return hue1.v > hue2.v
            }
        }
        
        // Combine results: greys first, then hues, then unparseable
        let sortedGreys = greys.map { $0.color }
        let sortedHues = hues.map { $0.color }
        return sortedGreys + sortedHues + unparseable
    }
    
    private static func parseHex(_ hex: String) -> (r: Double, g: Double, b: Double)? {
        var cleanHex = hex
        if cleanHex.hasPrefix("#") {
            cleanHex.removeFirst()
        }
        
        // Ensure it's 6 characters
        if cleanHex.count != 6 {
            return nil
        }
        
        // Parse the hex values using String.Index ranges
        let startIndex = cleanHex.startIndex
        let endIndex = cleanHex.endIndex
        
        guard let r = Int(cleanHex[startIndex..<cleanHex.index(startIndex, offsetBy: 2)], radix: 16),
              let g = Int(cleanHex[cleanHex.index(startIndex, offsetBy: 2)..<cleanHex.index(startIndex, offsetBy: 4)], radix: 16),
              let b = Int(cleanHex[cleanHex.index(startIndex, offsetBy: 4)..<endIndex], radix: 16) else {
            return nil
        }
        
        return (Double(r) / 255.0, Double(g) / 255.0, Double(b) / 255.0)
    }
    
    private static func hue(from r: Double, g: Double, b: Double) -> Double {
        let mx = max(r, g, b)
        let mn = min(r, g, b)
        let d = mx - mn
        
        if d == 0 {
            return 0
        }
        
        var h: Double
        if mx == r {
            h = 60 * ((g - b) / d)
            if h < 0 {
                h += 360
            }
        } else if mx == g {
            h = 60 * ((b - r) / d + 2)
        } else {
            h = 60 * ((r - g) / d + 4)
        }
        
        return h
    }
}