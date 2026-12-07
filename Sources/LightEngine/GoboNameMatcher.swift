import Foundation

public enum GoboNameMatcher {
    public static func key(_ name: String) -> String {
        let cleaned = name.lowercased().map { c -> String in
            if (c >= "a" && c <= "z") || (c >= "0" && c <= "9") {
                return String(c)
            } else {
                return " "
            }
        }.joined()
        
        let pieces = cleaned.split(separator: " ").filter { !$0.isEmpty }
        let filtered = pieces.filter { !$0.contains("gobo") && !$0.allSatisfy { $0 >= "0" && $0 <= "9" } }
        return filtered.joined(separator: " ")
    }
    
    public static func match(_ name: String, slots: [String]) -> Int? {
        let k = key(name)
        if k.isEmpty {
            return nil
        }
        
        let slotKeys = slots.map { key($0) }
        
        // Exact match
        for (index, slotKey) in slotKeys.enumerated() {
            if slotKey == k {
                return index
            }
        }
        
        // Partial match
        for (index, slotKey) in slotKeys.enumerated() {
            if !slotKey.isEmpty && (slotKey.contains(k) || k.contains(slotKey)) {
                return index
            }
        }
        
        return nil
    }
}