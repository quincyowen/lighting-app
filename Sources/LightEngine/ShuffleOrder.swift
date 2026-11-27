import Foundation

public enum ShuffleOrder {
    public static func shuffled(_ ids: [String], seed: UInt64) -> [String] {
        var a = ids
        var s = seed
        if a.count < 2 { return a }
        for i in stride(from: a.count - 1, to: 0, by: -1) {
            s = s &* 6364136223846793005 &+ 1442695040888963407
            let j = Int((s >> 33) % UInt64(i + 1))
            a.swapAt(i, j)
        }
        return a
    }
}