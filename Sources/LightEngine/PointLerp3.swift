import Foundation

public enum PointLerp3 {
    public static func lerp(_ a: [Double], _ b: [Double], t: Double) -> [Double]? {
        guard a.count == 3, b.count == 3 else {
            return nil
        }
        
        var result = [Double]()
        for i in 0..<3 {
            let value = a[i] + (b[i] - a[i]) * t
            result.append(value)
        }
        
        return result
    }
}
