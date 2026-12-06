import Foundation

public enum StripParenthetical {
    public static func strip(_ s: String) -> String {
        var result = ""
        var insideParentheses = false
        
        for char in s {
            if char == "(" {
                insideParentheses = true
            } else if char == ")" {
                insideParentheses = false
            } else if !insideParentheses {
                result.append(char)
            }
        }
        
        // Collapse runs of spaces into one space and trim whitespace at both ends
        let components = result.split(separator: " ")
        let trimmedResult = components.joined(separator: " ")
        
        return String(trimmedResult)
    }
}
