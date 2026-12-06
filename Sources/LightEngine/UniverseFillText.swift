import Foundation

public enum UniverseFillText {
    public static func text(used: Int, size: Int) -> String {
        if size <= 0 {
            return "0 of 0 (0%)"
        }
        
        let u = min(max(used, 0), size)
        let pct = Int((Double(u) / Double(size) * 100).rounded())
        return "\(u) of \(size) (\(pct)%)"
    }
}