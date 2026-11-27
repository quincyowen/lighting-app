import Foundation

public enum RGBWSplit {
    public static func split(red: Double, green: Double, blue: Double) -> [Double] {
        let w = min(red, green, blue)
        return [red - w, green - w, blue - w, w]
    }
    
    public static func merge(red: Double, green: Double, blue: Double, white: Double) -> [Double] {
        return [min(1, red + white), min(1, green + white), min(1, blue + white)]
    }
}