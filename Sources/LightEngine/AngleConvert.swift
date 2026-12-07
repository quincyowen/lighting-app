import Foundation

public enum AngleConvert {
    public static func radians(degrees: Double) -> Double {
        return degrees * Double.pi / 180
    }
    
    public static func degrees(radians: Double) -> Double {
        return radians * 180 / Double.pi
    }
}
