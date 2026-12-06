import Foundation

public enum ShowNameCheck {
    public static func problem(_ name: String, existing: [String]) -> String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmed.isEmpty {
            return "Name is empty"
        }
        
        if trimmed.count > 64 {
            return "Name is too long (max 64)"
        }
        
        if trimmed.hasPrefix(".") {
            return "Name can't start with a dot"
        }
        
        for char in trimmed {
            if "/\\:*?\"<>|".contains(char) {
                return "Name can't contain \"\(char)\""
            }
            
            if char.asciiValue.map({ $0 < 32 }) == true {
                return "Name can't contain control characters"
            }
        }
        
        for existingName in existing {
            if existingName.trimmingCharacters(in: .whitespacesAndNewlines).caseInsensitiveCompare(trimmed) == .orderedSame {
                return "A show named \(trimmed) already exists"
            }
        }
        
        return nil
    }
    
    public static func cleaned(_ name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmed.isEmpty {
            return "Untitled Show"
        }
        
        var result = ""
        var lastWasSpace = false
        
        for char in trimmed {
            if "/\\:*?\"<>|".contains(char) || char.asciiValue.map({ $0 < 32 }) == true {
                if !char.isWhitespace {
                    result += "-"
                } else {
                    if !lastWasSpace {
                        result += " "
                        lastWasSpace = true
                    }
                }
            } else {
                result += String(char)
                lastWasSpace = false
            }
        }
        
        // Collapse runs of whitespace to one space and trim
        let components = result.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
        result = components.joined(separator: " ")
        
        // Drop leading dots
        while result.hasPrefix(".") {
            result = String(result.dropFirst())
        }
        
        // Cut to 64 characters and trim again
        if result.count > 64 {
            result = String(result.prefix(64))
        }
        
        result = result.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if result.isEmpty {
            return "Untitled Show"
        }
        
        return result
    }
}