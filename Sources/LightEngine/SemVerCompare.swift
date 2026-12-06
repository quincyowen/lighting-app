import Foundation

public enum SemVerCompare {
    public static func parts(_ version: String) -> [Int]? {
        var t = version.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.hasPrefix("v") || t.hasPrefix("V") { t = String(t.dropFirst()) }
        if let i = t.firstIndex(where: { $0 == "-" || $0 == "+" }) { t = String(t[..<i]) }
        if t.isEmpty { return nil }
        var out: [Int] = []
        for piece in t.components(separatedBy: ".") {
            guard let v = Int(piece), v >= 0 else { return nil }
            out.append(v)
        }
        return out
    }

    public static func compare(_ a: String, _ b: String) -> Int? {
        guard let pa = parts(a), let pb = parts(b) else { return nil }
        let n = max(pa.count, pb.count)
        for i in 0..<n {
            let x = i < pa.count ? pa[i] : 0
            let y = i < pb.count ? pb[i] : 0
            if x < y { return -1 }
            if x > y { return 1 }
        }
        return 0
    }
}
