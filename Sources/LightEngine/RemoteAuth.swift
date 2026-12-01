import Foundation

public enum RemoteAuth {
    public static func bearer(_ header: String?) -> String? {
        guard let h = header?.trimmingCharacters(in: .whitespaces), h.count > 6 else { return nil }
        guard h.prefix(6).lowercased() == "bearer", h.dropFirst(6).first == " " else { return nil }
        let token = String(h.dropFirst(6)).trimmingCharacters(in: .whitespaces)
        guard !token.isEmpty, !token.contains(" ") else { return nil }
        return token
    }
    public static func constantTimeEquals(_ a: String, _ b: String) -> Bool {
        let x = Array(a.utf8), y = Array(b.utf8)
        guard x.count == y.count else { return false }
        var acc: UInt8 = 0
        for i in 0..<x.count { acc |= x[i] ^ y[i] }
        return acc == 0
    }
    public static func authorized(header: String?, token: String) -> Bool {
        guard !token.isEmpty, let t = bearer(header) else { return false }
        return constantTimeEquals(t, token)
    }
}
