import Foundation

public enum SafeFileName {
    public static func make(_ name: String) -> String {
        let bad: Set<Character> = ["/", "\\", ":", "*", "?", "\"", "<", ">", "|"]
        
        // Replace bad characters with dashes
        var result = ""
        for char in name {
            if bad.contains(char) {
                result += "-"
            } else {
                result += String(char)
            }
        }
        
        // Trim whitespace and dots from both ends
        while result.first == " " || result.first == "." {
            result.removeFirst()
        }
        while result.last == " " || result.last == "." {
            result.removeLast()
        }
        
        // If empty, return "Untitled"
        if result.isEmpty {
            return "Untitled"
        }
        
        // Keep at most first 100 characters
        if result.count > 100 {
            result = String(result.prefix(100))
        }
        
        return result
    }
}