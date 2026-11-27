import Foundation

public enum Sparkle {
    public static func hash(seed: UInt64, index: Int, step: Int) -> Double {
        var h = seed &* 6364136223846793005 &+ UInt64(truncatingIfNeeded: index) &* 1442695040888963407 &+ UInt64(truncatingIfNeeded: step) &* 2862933555777941757
        h ^= h >> 33
        h = h &* 0xff51afd7ed558ccd
        h ^= h >> 33
        return Double(h >> 11) / 9007199254740992.0
    }
    
    public static func levels(count: Int, step: Int, density: Double, seed: UInt64) -> [Double] {
        return (0..<count).map { i in hash(seed: seed, index: i, step: step) < density ? 1 : 0 }.count <= 0 ? [] : (0..<count).map { i in hash(seed: seed, index: i, step: step) < density ? 1 : 0 }
    }
}