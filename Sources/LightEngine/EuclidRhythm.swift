import Foundation

public enum EuclidRhythm {
    /// [] if steps <= 0.
    public static func pattern(hits k: Int, steps n: Int, rotate: Int) -> [Bool] {
        guard n > 0 else { return [] }
        let kk = min(max(k, 0), n)
        var base = [Bool](repeating: false, count: n)
        for i in 0..<n {
            base[i] = (i * kk) % n < kk
        }
        let r = ((rotate % n) + n) % n
        var out = [Bool](repeating: false, count: n)
        for i in 0..<n {
            out[(i + r) % n] = base[i]
        }
        return out
    }
    
    /// "x" for true, "." for false.
    public static func text(_ pattern: [Bool]) -> String {
        return pattern.map { $0 ? "x" : "." }.joined()
    }
}
