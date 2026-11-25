import Foundation

public enum ColorMath {
    public enum ColorControlKind: Equatable {
        case rgb, cmy, wheel, fixed
    }
    
    public static func controlKind(attributes: Set<String>, hasColorWheel: Bool) -> ColorControlKind {
        if attributes.contains(where: { ["red", "green", "blue"].contains($0) }) {
            return .rgb
        } else if attributes.contains(where: { ["cyan", "magenta", "yellow"].contains($0) }) {
            return .cmy
        } else if hasColorWheel || attributes.contains("color") {
            return .wheel
        } else {
            return .fixed
        }
    }
    
    public struct HSB: Equatable {
        public var hue: Double
        public var saturation: Double
        public var brightness: Double
        
        public init(hue: Double, saturation: Double, brightness: Double) {
            self.hue = hue
            self.saturation = saturation
            self.brightness = brightness
        }
    }
    
    public static func rgb(from hsb: HSB) -> (red: Double, green: Double, blue: Double) {
        var h = hsb.hue - floor(hsb.hue)
        let s = max(0, min(1, hsb.saturation))
        let v = max(0, min(1, hsb.brightness))
        
        if s == 0 {
            return (v, v, v)
        }
        
        h *= 6
        let i = Int(h)
        let f = h - Double(i)
        let p = v * (1 - s)
        let q = v * (1 - s * f)
        let t = v * (1 - s * (1 - f))
        
        switch i {
        case 0: return (v, t, p)
        case 1: return (q, v, p)
        case 2: return (p, v, t)
        case 3: return (p, q, v)
        case 4: return (t, p, v)
        case 5: return (v, p, q)
        default: return (0, 0, 0)
        }
    }
    
    public static func hsb(red: Double, green: Double, blue: Double) -> HSB {
        let max = Swift.max(red, green, blue)
        let min = Swift.min(red, green, blue)
        let delta = max - min
        
        let saturation = (max == 0) ? 0 : delta / max
        let brightness = max
        
        var hue: Double
        if max == min {
            hue = 0
        } else {
            switch max {
            case red:
                hue = (green - blue) / delta
            case green:
                hue = (blue - red) / delta + 2
            default: // blue
                hue = (red - green) / delta + 4
            }
        }
        
        let hsbHue = hue / 6
        // Wrap hue to ensure it's always in the range [0, 1)
        return HSB(hue: (hsbHue.truncatingRemainder(dividingBy: 1) + 1).truncatingRemainder(dividingBy: 1), saturation: saturation, brightness: brightness)
    }
    
    public static func levels(for hsb: HSB, attributes: Set<String>) -> [String: Double] {
        let kind = controlKind(attributes: attributes, hasColorWheel: false)
        
        switch kind {
        case .rgb:
            let rgb = self.rgb(from: hsb)
            var result: [String: Double] = [:]
            if attributes.contains("red") {
                result["red"] = rgb.red
            }
            if attributes.contains("green") {
                result["green"] = rgb.green
            }
            if attributes.contains("blue") {
                result["blue"] = rgb.blue
            }
            return result
            
        case .cmy:
            let rgb = self.rgb(from: hsb)
            var result: [String: Double] = [:]
            if attributes.contains("cyan") {
                result["cyan"] = 1 - rgb.red
            }
            if attributes.contains("magenta") {
                result["magenta"] = 1 - rgb.green
            }
            if attributes.contains("yellow") {
                result["yellow"] = 1 - rgb.blue
            }
            return result
            
        case .wheel, .fixed:
            return [:]
        }
    }
    
    public static func hsb(levels: [String: Double]) -> HSB? {
        // Check for RGB values first
        if levels.keys.contains(where: { ["red", "green", "blue"].contains($0) }) {
            let red = levels["red"] ?? 0
            let green = levels["green"] ?? 0
            let blue = levels["blue"] ?? 0
            return hsb(red: red, green: green, blue: blue)
        }
        
        // Check for CMY values
        if levels.keys.contains(where: { ["cyan", "magenta", "yellow"].contains($0) }) {
            let cyan = levels["cyan"] ?? 0
            let magenta = levels["magenta"] ?? 0
            let yellow = levels["yellow"] ?? 0
            
            // Convert CMY to RGB and then to HSB
            let red = 1 - cyan
            let green = 1 - magenta
            let blue = 1 - yellow
            return hsb(red: red, green: green, blue: blue)
        }
        
        return nil
    }
}