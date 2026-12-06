import Foundation

public enum SceneNameClean {
    public static func clean(_ name: String, maxLength: Int) -> String {
        // Step 1: Replace newlines, tabs, carriage returns with spaces and delete other control characters
        let controlCharacters = CharacterSet.controlCharacters
        var result = name.replacingOccurrences(of: "\n", with: " ")
        result = result.replacingOccurrences(of: "\t", with: " ")
        result = result.replacingOccurrences(of: "\r", with: " ")
        result = result.components(separatedBy: controlCharacters).joined()
        
        // Step 2: Collapse runs of whitespace into one space
        let whitespace = CharacterSet.whitespacesAndNewlines
        let components = result.components(separatedBy: whitespace)
        result = components.filter { !$0.isEmpty }.joined(separator: " ")
        
        // Step 3: Trim whitespace
        result = result.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Step 4: Truncate to maxLength if specified
        if maxLength > 0 && result.count > maxLength {
            result = String(result.prefix(maxLength))
            // Trim trailing whitespace again after truncation
            result = result.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        // Step 5: Empty result becomes "Untitled"
        if result.isEmpty {
            return "Untitled"
        }
        
        return result
    }
}