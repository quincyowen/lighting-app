import Foundation

public enum EffectPatterns {
    public static func fill(count: Int, t: Double) -> [Double] {
        let f = min(1, max(0, t)) * Double(count)
        return (0..<count).map { i in min(1, max(0, f - Double(i))) }
    }
    
    public static func yoyo(_ t: Double) -> Double {
        let w = t - t.rounded(.down)
        return 1 - abs(2 * w - 1)
    }
    
    public static func meteor(count: Int, t: Double, tail: Double) -> [Double] {
        let h = (t - t.rounded(.down)) * Double(count)
        let L = tail <= 0 ? 1 : tail
        return (0..<count).map { i in
            let d = h - Double(i)
            return (d >= 0 && d < L) ? 1 - d / L : 0
        }
    }
}