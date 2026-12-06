import Foundation

public enum ConnectionAge {
    public static func text(secondsSinceLastSeen s: Double?, liveWithin: Double) -> String {
        guard let raw = s else { return "Never connected" }
        let v = (raw.isFinite && raw > 0) ? raw : 0
        if v < liveWithin { return "Live" }
        let n = Int(v.rounded(.down))
        if n < 60 { return "\(n)s ago" }
        if n < 3600 { return "\(n / 60)m ago" }
        if n < 86400 { return "\(n / 3600)h ago" }
        return "\(n / 86400)d ago"
    }
}
