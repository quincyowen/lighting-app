import Foundation

public enum MiddleTruncate {
    public static func truncate(_ text: String, max limit: Int) -> String {
        if text.count <= limit { return text }
        if limit <= 0 { return "" }
        if limit == 1 { return "…" }
        let keep = limit - 1
        let head = (keep + 1) / 2
        let tail = keep / 2
        return String(text.prefix(head)) + "…" + String(text.suffix(tail))
    }
}
