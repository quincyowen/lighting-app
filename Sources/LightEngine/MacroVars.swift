import Foundation

public enum MacroVars {
    public static func expand(_ text: String, vars: [String: String]) -> String {
        var result = ""
        var index = text.startIndex
        
        while index < text.endIndex {
            let char = text[index]
            
            if char == "$" {
                let nextIndex = text.index(after: index)
                
                // Check for double dollar sign
                if nextIndex < text.endIndex && text[nextIndex] == "$" {
                    result.append("$")
                    index = text.index(after: nextIndex)
                    continue
                }
                
                // Look for the variable name
                var nameStart = index
                index = nextIndex
                
                while index < text.endIndex {
                    let currentChar = text[index]
                    if currentChar.isLetter || currentChar.isNumber || currentChar == "_" {
                        index = text.index(after: index)
                    } else {
                        break
                    }
                }
                
                // Extract the potential variable name
                let nameRange = text.index(after: nameStart)..<index
                let name = String(text[nameRange])
                
                if !name.isEmpty {
                    // Find matching key in vars (case-insensitive, sorted order)
                    let sortedKeys = vars.keys.sorted { $0.lowercased() < $1.lowercased() }
                    if let matchedKey = sortedKeys.first(where: { $0.lowercased() == name.lowercased() }),
                       let value = vars[matchedKey] {
                        result.append(value)
                    } else {
                        // No match found, keep the original token
                        result.append("$" + name)
                    }
                } else {
                    // Just a single "$" at the end or followed by invalid character
                    result.append("$")
                }
            } else {
                result.append(char)
                index = text.index(after: index)
            }
        }
        
        return result
    }
    
    public static func names(in text: String) -> [String] {
        var names: [String] = []
        var index = text.startIndex
        
        while index < text.endIndex {
            let char = text[index]
            
            if char == "$" {
                let nextIndex = text.index(after: index)
                
                // Check for double dollar sign
                if nextIndex < text.endIndex && text[nextIndex] == "$" {
                    index = text.index(after: nextIndex)
                    continue
                }
                
                // Look for the variable name
                var nameStart = index
                index = nextIndex
                
                while index < text.endIndex {
                    let currentChar = text[index]
                    if currentChar.isLetter || currentChar.isNumber || currentChar == "_" {
                        index = text.index(after: index)
                    } else {
                        break
                    }
                }
                
                // Extract the potential variable name
                let nameRange = text.index(after: nameStart)..<index
                let name = String(text[nameRange])
                
                if !name.isEmpty {
                    // Check if we already have this name (case-insensitive)
                    if !names.contains(where: { $0.lowercased() == name.lowercased() }) {
                        names.append(name)
                    }
                } else {
                    // Just a single "$" at the end or followed by invalid character
                    continue
                }
            } else {
                index = text.index(after: index)
            }
        }
        
        return names
    }
}