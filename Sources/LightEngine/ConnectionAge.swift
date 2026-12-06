import Foundation

public enum ConnectionAge {
    public static func text(secondsSinceLastSeen s: Double?, liveWithin: Double) -> String {
        guard let s = s, s.isFinite, s >= 0 else {
            return "Never connected"
        }
        
        if s < liveWithin {
            return "Live"
        }
        
        let n = Int(s.rounded(.down))
        
        if n < 60 {
            return "\(n)s ago"
        } else if n < 3600 {
            return "\(n / 60)m ago"
        } else if n < 86400 {
            return "\(n / 3600)h ago"
        } else {
            return "\(n / 86400)d ago"
        }
    }
}
