import Foundation

public enum UniverseStats {
    public static func activeCount(_ levels: [UInt8]) -> Int {
        return levels.filter { $0 > 0 }.count
    }
    
    public static func maxLevel(_ levels: [UInt8]) -> UInt8 {
        return levels.max() ?? 0
    }
    
    public static func firstActive(_ levels: [UInt8]) -> Int? {
        if let index = levels.firstIndex(where: { $0 > 0 }) {
            return index + 1
        }
        return nil
    }
    
    public static func lastActive(_ levels: [UInt8]) -> Int? {
        if let index = levels.lastIndex(where: { $0 > 0 }) {
            return index + 1
        }
        return nil
    }
    
    public static func summary(_ levels: [UInt8]) -> String {
        let count = activeCount(levels)
        let max = maxLevel(levels)
        if count == 0 {
            return "silent"
        } else {
            if let first = firstActive(levels), let last = lastActive(levels) {
                return "\(count) active, max \(max), \(first)-\(last)"
            } else {
                return "\(count) active, max \(max)"
            }
        }
    }
}
