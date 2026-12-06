import Foundation

public enum MCPBoolArg {
    public static func parse(_ value: Any?) -> Bool? {
        if let b = value as? Bool {
            return b
        }
        
        if let i = value as? Int {
            switch i {
            case 0: return false
            case 1: return true
            default: return nil
            }
        }
        
        if let d = value as? Double {
            switch d {
            case 0.0: return false
            case 1.0: return true
            default: return nil
            }
        }
        
        if let s = value as? String {
            let trimmed = s.trimmingCharacters(in: .whitespaces).lowercased()
            switch trimmed {
            case "true", "yes", "on", "1": return true
            case "false", "no", "off", "0": return false
            default: return nil
            }
        }
        
        return nil
    }
}
