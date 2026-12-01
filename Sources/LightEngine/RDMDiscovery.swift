import Foundation

public enum RDMDiscovery {
    public static func decode(_ bytes: [UInt8]) -> [Int]? {
        var i = 0
        while i < bytes.count && i < 7 && bytes[i] == 0xFE { i += 1 }
        guard i < bytes.count, bytes[i] == 0xAA, bytes.count - (i + 1) >= 16 else { return nil }
        let e = Array(bytes[(i + 1)..<(i + 13)])
        let c = Array(bytes[(i + 13)..<(i + 17)])
        let uid = (0..<6).map { Int(e[2 * $0] & e[2 * $0 + 1]) }
        let checksum = Int(c[0] & c[1]) << 8 | Int(c[2] & c[3])
        guard checksum == e.reduce(0, { $0 + Int($1) }) & 0xFFFF else { return nil }
        return [uid[0] << 8 | uid[1], uid[2] << 24 | uid[3] << 16 | uid[4] << 8 | uid[5]]
    }
    public static func split(lo: Int, hi: Int) -> [[Int]] {
        if lo > hi { return [] }
        if lo == hi { return [[lo, lo]] }
        let mid = lo + (hi - lo) / 2
        return [[lo, mid], [mid + 1, hi]]
    }
}
