import Foundation

public enum LongDurationText {
    public static func text(seconds: Double) -> String {
        let total = Int(max(seconds, 0).rounded())
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        
        if h > 0 {
            return "\(h)h \(String(format: "%02d", m))m"
        } else if m > 0 {
            return "\(m)m \(String(format: "%02d", s))s"
        } else {
            return "\(s)s"
        }
    }
}