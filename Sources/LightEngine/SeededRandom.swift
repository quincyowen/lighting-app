import Foundation

public struct SeededRandom {
    private var state: UInt64

    public init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    public mutating func next() -> UInt64 {
        var x = state
        x ^= x >> 12
        x ^= x << 25
        x ^= x >> 27
        state = x
        return x &* 0x2545F4914F6CDD1D
    }

    /// 0 ..< 1
    public mutating func nextDouble() -> Double {
        return Double(next() >> 11) / 9007199254740992.0
    }

    public mutating func nextInt(below n: Int) -> Int {
        if n <= 0 {
            return 0
        }
        return Int(next() % UInt64(n))
    }
}
