import Foundation

public enum ShutterLabel {
    public static func name(_ state: ShutterMap.State) -> String {
        switch state {
        case .closed: return "Closed"
        case .open: return "Open"
        case .strobe: return "Strobe"
        case .pulse: return "Pulse"
        }
    }
    
    public static func key(_ state: ShutterMap.State) -> String {
        switch state {
        case .closed: return "C"
        case .open: return "O"
        case .strobe: return "S"
        case .pulse: return "P"
        }
    }
    
    public static func parse(_ text: String) -> ShutterMap.State? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        let lowercased = trimmed.lowercased()
        
        switch lowercased {
        case "closed", "c": return .closed
        case "open", "o": return .open
        case "strobe", "s": return .strobe
        case "pulse", "p": return .pulse
        default: return nil
        }
    }
}