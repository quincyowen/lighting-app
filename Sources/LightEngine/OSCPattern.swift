import Foundation

public enum OSCPattern {
    /// Matches ONE path component (no "/") against an OSC pattern. Case-sensitive.
    public static func matches(_ pattern: String, _ name: String) -> Bool {
        return match(Array(pattern), 0, Array(name), 0)
    }

    /// Splits both on "/" (dropping empty pieces); true when the piece counts are equal and every piece matches.
    public static func matchesPath(_ pattern: String, _ address: String) -> Bool {
        let p = pattern.split(separator: "/").map(String.init)
        let a = address.split(separator: "/").map(String.init)
        guard p.count == a.count else { return false }
        for i in 0..<p.count where !matches(p[i], a[i]) { return false }
        return true
    }

    private static func match(_ p: [Character], _ pi: Int, _ n: [Character], _ ni: Int) -> Bool {
        if pi == p.count { return ni == n.count }
        let c = p[pi]
        switch c {
        case "*":
            var k = ni
            while k <= n.count {
                if match(p, pi + 1, n, k) { return true }
                k += 1
            }
            return false
        case "?":
            return ni < n.count && match(p, pi + 1, n, ni + 1)
        case "[":
            guard ni < n.count, let close = p[(pi + 1)...].firstIndex(of: "]") else { return false }
            var set = Array(p[(pi + 1)..<close])
            var negate = false
            if set.first == "!" { negate = true; set.removeFirst() }
            var found = false
            var i = 0
            while i < set.count {
                if i + 2 < set.count && set[i + 1] == "-" {
                    if set[i] <= n[ni] && n[ni] <= set[i + 2] { found = true }
                    i += 3
                } else {
                    if set[i] == n[ni] { found = true }
                    i += 1
                }
            }
            return found != negate && match(p, close + 1, n, ni + 1)
        case "{":
            guard let close = p[(pi + 1)...].firstIndex(of: "}") else { return false }
            let alternatives = String(p[(pi + 1)..<close]).split(separator: ",", omittingEmptySubsequences: false)
            let rest = Array(p[(close + 1)...])
            for alt in alternatives {
                if match(Array(alt) + rest, 0, n, ni) { return true }
            }
            return false
        default:
            return ni < n.count && n[ni] == c && match(p, pi + 1, n, ni + 1)
        }
    }
}