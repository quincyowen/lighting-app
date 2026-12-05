import Foundation

public enum ColorTemperatureRGB {
    /// Approximate RGB (0...255 each) of a black-body light at `kelvin`.
    public static func rgb(kelvin: Double) -> [Int] {
        let k = min(max(kelvin, 1000), 40000)
        let t = k / 100
        
        let red: Double
        if t <= 66 {
            red = 255
        } else {
            red = 329.698727446 * pow(Double(t - 60), -0.1332047592)
        }
        
        let green: Double
        if t <= 66 {
            green = 99.4708025861 * log(Double(t)) - 161.1195681661
        } else {
            green = 288.1221695283 * pow(Double(t - 60), -0.0755148492)
        }
        
        let blue: Double
        if t >= 66 {
            blue = 255
        } else if t <= 19 {
            blue = 0
        } else {
            blue = 138.5177312231 * log(Double(t - 10)) - 305.0447927307
        }
        
        let r = Int(red.rounded())
        let g = Int(green.rounded())
        let b = Int(blue.rounded())
        
        return [max(0, min(r, 255)), max(0, min(g, 255)), max(0, min(b, 255))]
    }
}