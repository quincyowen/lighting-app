import Foundation

public enum FlickerNoise {
    /// 0 ..< 1, deterministic.
    public static func hash(_ i: Int, seed: UInt32) -> Double {
        var h = UInt32(truncatingIfNeeded: i) &* 2654435761
        h ^= seed
        h ^= h >> 16
        h = h &* 0x85EBCA6B
        h ^= h >> 13
        return Double(h) / 4294967296.0
    }
    
    public static func noise(_ x: Double, seed: UInt32) -> Double {
        let i = Int(floor(x))
        let f = x - floor(x)
        let s = f * f * (3 - 2 * f)
        let a = hash(i, seed: seed)
        let b = hash(i + 1, seed: seed)
        return a + (b - a) * s
    }
    
    public static func candle(time: Double, speed: Double, depth: Double, seed: UInt32) -> Double {
        let clampedDepth = max(0, min(1, depth))
        let effectiveSpeed = max(0, speed)
        return 1 - clampedDepth * noise(time * effectiveSpeed, seed: seed)
    }
}