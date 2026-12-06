import Foundation

public struct WheelHS: Equatable {
    public var hue: Double
    public var saturation: Double
    public init(hue: Double, saturation: Double) {
        self.hue = hue
        self.saturation = saturation
    }
}

public enum HueWheelPoint {
    public static func hs(x: Double, y: Double, radius: Double) -> WheelHS? {
        if radius <= 0 {
            return nil
        }
        
        let dist = sqrt(x * x + y * y)
        let saturation = min(dist / radius, 1)
        
        if dist == 0 {
            return WheelHS(hue: 0, saturation: saturation)
        }
        
        let hueRad = atan2(y, x)
        var hue = hueRad * 180 / Double.pi
        
        if hue < 0 {
            hue += 360
        }
        
        return WheelHS(hue: hue, saturation: saturation)
    }
    
    public static func point(hue: Double, saturation: Double, radius: Double) -> [Double] {
        let s = min(max(saturation, 0), 1)
        let h = hue.truncatingRemainder(dividingBy: 360)
        let hRad = h * Double.pi / 180
        
        let x = radius * s * cos(hRad)
        let y = radius * s * sin(hRad)
        
        return [x, y]
    }
}