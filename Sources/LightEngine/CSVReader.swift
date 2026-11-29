import Foundation

public enum CSVReader {
    public static func rows(_ text: String, separator: Character = ",") -> [[String]] {
        // Drop leading byte-order mark
        let text = text.hasPrefix("\u{FEFF}") ? String(text.dropFirst()) : text
        
        var result: [[String]] = []
        var currentRow: [String] = []
        var currentField = ""
        var inQuotes = false
        var fieldQuoted = false
        
        var index = text.startIndex
        while index < text.endIndex {
            let char = text[index]
            
            if char == "\"" {
                if inQuotes {
                    // Check if this is an escaped quote
                    let nextIndex = text.index(after: index)
                    if nextIndex < text.endIndex && text[nextIndex] == "\"" {
                        currentField.append("\"")
                        index = nextIndex // Skip the next quote
                    } else {
                        // End of quoted field
                        inQuotes = false
                    }
                } else if currentField.isEmpty && !fieldQuoted {
                    // Start of quoted field
                    inQuotes = true
                    fieldQuoted = true
                } else {
                    currentField.append(char)
                }
            } else if char == separator && !inQuotes {
                // Separator outside quotes ends a field
                currentRow.append(currentField)
                currentField = ""
                fieldQuoted = false
            } else if (char == "\n" || char == "\r" || char == "\r\n") && !inQuotes {
                // Row end outside quotes ends a row
                let nextIndex = text.index(after: index)
                
                // Handle \r\n sequence properly
                if char == "\r" && nextIndex < text.endIndex && text[nextIndex] == "\n" {
                    index = nextIndex // Skip the \n character too
                }
                
                currentRow.append(currentField)
                currentField = ""
                
                // Only add row if it's not a blank line (single empty unquoted field)
                if !(currentRow.count == 1 && currentRow[0].isEmpty && !fieldQuoted) {
                    result.append(currentRow)
                }
                currentRow = []
                fieldQuoted = false
            } else {
                // Regular character
                currentField.append(char)
            }
            
            index = text.index(after: index)
        }
        
        // Handle the last field and row
        if !currentField.isEmpty || !currentRow.isEmpty || fieldQuoted {
            currentRow.append(currentField)
            result.append(currentRow)
        }
        
        return result
    }
}