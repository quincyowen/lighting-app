import Foundation

public enum TallyLight {
    /// "blind", "live", "next" or "off".
    public static func state(isLive: Bool, isNext: Bool, blind: Bool) -> String {
        if blind {
            return "blind"
        } else if isLive {
            return "live"
        } else if isNext {
            return "next"
        } else {
            return "off"
        }
    }
    
    public static func tag(_ state: String) -> String {
        switch state {
        case "live":
            return "LIVE"
        case "next":
            return "NEXT"
        case "blind":
            return "BLIND"
        default:
            return ""
        }
    }
}
