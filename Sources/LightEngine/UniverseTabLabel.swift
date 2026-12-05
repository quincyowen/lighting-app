import Foundation

public enum UniverseTabLabel {
    /// Tab text such as "U1 · 37/512 · 3 fixtures".
    public static func text(universe: Int, usedChannels: Int, fixtures: Int) -> String {
        if fixtures <= 0 {
            return "U\(universe) · empty"
        } else {
            let used = min(max(usedChannels, 0), 512)
            let noun = fixtures == 1 ? "fixture" : "fixtures"
            return "U\(universe) · \(used)/512 · \(fixtures) \(noun)"
        }
    }
    
    /// Share of the 512 channels in use, 0...1.
    public static func usage(usedChannels: Int) -> Double {
        return Double(min(max(usedChannels, 0), 512)) / 512
    }
    
    /// "ok", "nearly full" or "full".
    public static func level(usedChannels: Int) -> String {
        let u = usage(usedChannels: usedChannels)
        if u >= 1 {
            return "full"
        } else if u >= 0.9 {
            return "nearly full"
        } else {
            return "ok"
        }
    }
}
