import Foundation

public enum PositionFlip {
    public static func flip(pan: Double, tilt: Double, panRange: Double) -> [Double]? {
        let p2 = pan >= 0 ? pan - 180 : pan + 180
        let t2 = -tilt
        
        if abs(p2) > panRange / 2 {
            return nil
        }
        
        return [p2, t2]
    }
    
    public static func degrees(normalized: Double, range: Double) -> Double {
        return (normalized - 0.5) * range
    }
    
    public static func normalized(degrees: Double, range: Double) -> Double {
        return degrees / range + 0.5
    }
}