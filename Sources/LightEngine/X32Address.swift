import Foundation

public enum X32Address {
    public static func mute(channel: Int) -> String? {
        guard channel >= 1 && channel <= 32 else { return nil }
        let nn = channel < 10 ? "0\(channel)" : "\(channel)"
        return "/ch/\(nn)/mix/on"
    }
    
    public static func fader(channel: Int) -> String? {
        guard channel >= 1 && channel <= 32 else { return nil }
        let nn = channel < 10 ? "0\(channel)" : "\(channel)"
        return "/ch/\(nn)/mix/fader"
    }
    
    public static func channel(of address: String) -> Int? {
        let parts = address.components(separatedBy: "/")
        guard parts.count >= 3, parts[0] == "", parts[1] == "ch", parts[2].count == 2 else { return nil }
        
        let nn = parts[2]
        guard let channel = Int(nn), channel >= 1 && channel <= 32 else { return nil }
        
        return channel
    }
}
