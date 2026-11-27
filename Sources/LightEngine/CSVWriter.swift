import Foundation

public enum CSVWriter {
    public static func field(_ value: String) -> String {
        // Check if we need to quote the field
        let needsQuoting = value.contains("\"") || 
                          value.contains(",") || 
                          value.contains("\n") || 
                          value.contains("\r") ||
                          value.hasPrefix(" ") || 
                          value.hasSuffix(" ")
        
        if needsQuoting {
            // Escape quotes by replacing " with ""
            let escapedValue = value.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escapedValue)\""
        }
        
        return value
    }
    
    public static func line(_ fields: [String]) -> String {
        return fields.map(field).joined(separator: ",")
    }
    
    public static func document(_ rows: [[String]]) -> String {
        if rows.isEmpty {
            return ""
        }
        return rows.map(line).joined(separator: "\n") + "\n"
    }
}