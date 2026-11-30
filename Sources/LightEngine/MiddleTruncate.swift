import Foundation

public enum MiddleTruncate {
    public static func truncate(_ text: String, max limit: Int) -> String {
        guard limit > 0 else {
            return limit == 1 ? "…" : ""
        }
        
        let keep = limit - 1
        let head = (keep + 1) / 2
        let tail = keep / 2
        
        let headString = String(text.prefix(head))
        let tailString = String(text.suffix(tail))
        
        return headString + "…" + tailString
    }
}
