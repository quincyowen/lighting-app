import Foundation

public enum TruncateMiddle {
    /// At most `limit` characters; "…" counts as one character.
    public static func text(_ s: String, limit: Int) -> String {
        let chars = Array(s)
        if chars.count <= limit {
            return s
        }
        if limit <= 0 {
            return ""
        }
        if limit == 1 {
            return "…"
        }
        let keep = limit - 1
        let head = (keep + 1) / 2
        let tail = keep - head
        var result = ""
        for i in 0..<head {
            result.append(chars[i])
        }
        result.append("…")
        for i in (chars.count - tail)..<chars.count {
            result.append(chars[i])
        }
        return result
    }
}
