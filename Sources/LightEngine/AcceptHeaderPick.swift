import Foundation

public struct AcceptEntry: Equatable {
    public var type: String
    public var q: Double

    public init(type: String, q: Double) {
        self.type = type
        self.q = q
    }
}

public enum AcceptHeaderPick {
    public static func entries(_ header: String) -> [AcceptEntry] {
        var out: [AcceptEntry] = []
        for piece in header.components(separatedBy: ",") {
            let parts = piece.components(separatedBy: ";").map { $0.trimmingCharacters(in: .whitespaces) }
            guard let first = parts.first?.lowercased(), !first.isEmpty else { continue }
            var q = 1.0
            for p in parts.dropFirst() {
                let lower = p.lowercased()
                if lower.hasPrefix("q=") {
                    q = Double(String(lower.dropFirst(2))) ?? 1
                }
            }
            out.append(AcceptEntry(type: first, q: min(max(q, 0), 1)))
        }
        return out
    }

    private static func quality(_ offered: String, _ list: [AcceptEntry]) -> Double {
        let o = offered.lowercased()
        let major = o.components(separatedBy: "/").first ?? o
        var bestRank = -1
        var q = 0.0
        for e in list {
            var rank = -1
            if e.type == o { rank = 2 }
            else if e.type == major + "/*" { rank = 1 }
            else if e.type == "*/*" { rank = 0 }
            if rank > bestRank {
                bestRank = rank
                q = e.q
            }
        }
        return bestRank < 0 ? 0 : q
    }

    public static func best(_ header: String?, offered: [String]) -> String? {
        guard let header, !header.trimmingCharacters(in: .whitespaces).isEmpty else { return offered.first }
        let list = entries(header)
        var pick: String?
        var top = 0.0
        for o in offered {
            let q = quality(o, list)
            if q > top {
                top = q
                pick = o
            }
        }
        return pick
    }
}
