import Foundation

public enum PositionMirror {
    public static func mirror(_ pan: Double) -> Double {
        return 1 - pan
    }
    
    public static func mirrorRight(xs: [Double], pans: [Double]) -> [Double] {
        let n = min(xs.count, pans.count)
        if n == 0 {
            return []
        }
        
        let center = (xs[0..<n].min()! + xs[0..<n].max()!) / 2
        return (0..<n).map { i in
            xs[i] > center ? mirror(pans[i]) : pans[i]
        }
    }
}