import Foundation

public enum AgoText {
    /// seconds > 0 means in the past, < 0 means in the future.
    public static func text(seconds: Double) -> String {
        let s = abs(seconds)
        if s < 45 { return "just now" }
        let p = phrase(s)
        return seconds > 0 ? p + " ago" : "in " + p
    }

    private static func phrase(_ s: Double) -> String {
        
        if s < 45 {
            return "just now"
        } else if s < 90 {
            return "1 min"
        } else if s < 3600 {
            let minutes = Int((s / 60).rounded())
            return "\(minutes) min"
        } else if s < 5400 {
            return "1 hour"
        } else if s < 86400 {
            let hours = Int((s / 3600).rounded())
            return "\(hours) hours"
        } else if s < 172800 {
            return "1 day"
        } else {
            let days = Int(s / 86400)
            return "\(days) days"
        }
    }
}
