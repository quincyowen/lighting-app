import Foundation

public enum AspectRatioText {
    public static func gcd(_ a: Int, _ b: Int) -> Int {
        let absA = abs(a)
        let absB = abs(b)
        
        if absA == 0 {
            return absB
        }
        if absB == 0 {
            return absA
        }
        
        var gcd = 1
        var smaller = min(absA, absB)
        
        for i in 2...smaller {
            if absA % i == 0 && absB % i == 0 {
                gcd = i
            }
        }
        
        return gcd
    }
    
    public static func text(width: Int, height: Int) -> String {
        if width <= 0 || height <= 0 {
            return "--"
        }
        
        let g = gcd(width, height)
        return "\(width / g):\(height / g)"
    }
}
