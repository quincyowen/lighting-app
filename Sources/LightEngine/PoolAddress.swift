import Foundation

public enum PoolAddress {
    public static func parse(_ text: String) -> [Int]? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        let parts = trimmed.split(separator: ".", omittingEmptySubsequences: false)
        
        guard parts.count == 2 else {
            return nil
        }
        
        guard let type = Int(parts[0]),
              let slot = Int(parts[1]),
              type >= 1,
              slot >= 1 else {
            return nil
        }
        
        return [type, slot]
    }
    
    public static func format(type: Int, slot: Int) -> String {
        return "\(type).\(slot)"
    }
    
    public static func poolName(_ type: Int) -> String {
        switch type {
        case 1: return "Dimmer"
        case 2: return "Position"
        case 3: return "Gobo"
        case 4: return "Color"
        case 5: return "Beam"
        case 6: return "Focus"
        case 7: return "Control"
        case 8: return "Shapers"
        case 9: return "Video"
        default: return ""
        }
    }
}