import Foundation

public enum HTTPMethodAllow {
    private static let order = ["GET", "HEAD", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"]

    public static func normalized(_ method: String) -> String {
        method.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    }

    public static func isAllowed(_ method: String, allowed: [String]) -> Bool {
        let n = normalized(method)
        let list = allowed.map { normalized($0) }
        if n == "OPTIONS" { return true }
        if n == "HEAD" && list.contains("GET") { return true }
        return list.contains(n)
    }

    public static func allowHeader(_ allowed: [String]) -> String {
        var set = Set(allowed.map { normalized($0) }.filter { !$0.isEmpty })
        set.insert("OPTIONS")
        if set.contains("GET") { set.insert("HEAD") }
        var known: [String] = []
        for m in order where set.contains(m) { known.append(m) }
        let others = set.filter { !order.contains($0) }.sorted()
        return (known + others).joined(separator: ", ")
    }
}
