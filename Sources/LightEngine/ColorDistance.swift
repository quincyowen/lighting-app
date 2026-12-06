import Foundation

public enum ColorDistance {
    public static func distance(_ a: (r: Double, g: Double, b: Double), _ b: (r: Double, g: Double, b: Double)) -> Double {
        return sqrt(pow(a.r - b.r, 2) + pow(a.g - b.g, 2) + pow(a.b - b.b, 2))
    }
    
    public static func nearestIndex(of color: (r: Double, g: Double, b: Double), in palette: [(r: Double, g: Double, b: Double)]) -> Int? {
        guard !palette.isEmpty else {
            return nil
        }
        
        var minDistance = Double.infinity
        var nearestIndex: Int?
        
        for (index, paletteColor) in palette.enumerated() {
            let dist = distance(color, paletteColor)
            if dist < minDistance {
                minDistance = dist
                nearestIndex = index
            }
        }
        
        return nearestIndex
    }
}