import Foundation

public enum GoboIdParse {
    public static func slot(_ text: String) -> Int? {
        var s = text.trimmingCharacters(in: .whitespaces).lowercased()
        
        // Strip prefix
        if s.hasPrefix("gobo") {
            s.removeFirst(4)
        } else if s.first == "g" || s.first == "#" {
            s.removeFirst()
        }
        
        // Remove separator character if present
        if s.first == " " || s.first == "-" || s.first == "_" {
            s.removeFirst()
        }
        
        // Check if remaining string is 1-3 digits
        let chars = Array(s)
        guard chars.count >= 1 && chars.count <= 3 else { return nil }
        
        for char in chars {
            guard char >= "0" && char <= "9" else { return nil }
        }
        
        // Convert to integer
        guard let value = Int(s) else { return nil }
        
        // Check range
        if value >= 1 && value <= 255 {
            return value
        }
        
        return nil
    }
}