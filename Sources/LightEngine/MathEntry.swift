import Foundation

public enum MathEntry {
    public static func evaluate(_ text: String) -> Double? {
        // Remove all spaces
        let cleanedText = text.replacingOccurrences(of: " ", with: "")
        
        // Check for empty string
        guard !cleanedText.isEmpty else {
            return nil
        }
        
        // Parse the expression using a recursive descent parser approach
        var index = cleanedText.startIndex
        
        // Helper function to parse a number (including unary minus)
        func parseNumber() -> Double? {
            // Skip whitespace (though there shouldn't be any after space removal)
            if index >= cleanedText.endIndex {
                return nil
            }
            
            let char = cleanedText[index]
            
            // Check for unary minus at start or after operator
            var isNegative = false
            if char == "-" {
                // Only treat as unary minus if it's at the beginning or after an operator
                if index == cleanedText.startIndex || 
                   cleanedText[ cleanedText.index(before: index)] == "+" || 
                   cleanedText[ cleanedText.index(before: index)] == "-" ||
                   cleanedText[ cleanedText.index(before: index)] == "*" ||
                   cleanedText[ cleanedText.index(before: index)] == "/" {
                    isNegative = true
                    index = cleanedText.index(after: index)
                }
            }
            
            // Parse the number part
            var numberString = ""
            while index < cleanedText.endIndex && (cleanedText[index].isNumber || cleanedText[index] == ".") {
                numberString.append(cleanedText[index])
                index = cleanedText.index(after: index)
            }
            
            // Check if we parsed a valid number
            guard !numberString.isEmpty else {
                return nil
            }
            
            guard let number = Double(numberString) else {
                return nil
            }
            
            return isNegative ? -number : number
        }
        
        // Helper function to parse addition and subtraction (lowest precedence)
        func parseAddition() -> Double? {
            var result = parseMultiplication()
            if result == nil { return nil }
            
            while index < cleanedText.endIndex {
                let char = cleanedText[index]
                if char == "+" || char == "-" {
                    index = cleanedText.index(after: index)
                    let nextValue = parseMultiplication()
                    if nextValue == nil { return nil }
                    
                    if char == "+" {
                        result! += nextValue!
                    } else {
                        result! -= nextValue!
                    }
                } else {
                    break
                }
            }
            
            return result
        }
        
        // Helper function to parse multiplication and division (higher precedence)
        func parseMultiplication() -> Double? {
            var result = parseNumber()
            if result == nil { return nil }
            
            while index < cleanedText.endIndex {
                let char = cleanedText[index]
                if char == "*" || char == "/" {
                    index = cleanedText.index(after: index)
                    let nextValue = parseNumber()
                    if nextValue == nil { return nil }
                    
                    if char == "*" {
                        result! *= nextValue!
                    } else {
                        if nextValue! == 0 {
                            return nil // Division by zero
                        }
                        result! /= nextValue!
                    }
                } else {
                    break
                }
            }
            
            return result
        }
        
        // Start parsing from the highest level
        let result = parseAddition()
        
        // Check if we consumed the entire expression
        if index < cleanedText.endIndex {
            return nil // Extra characters at end
        }
        
        return result
    }
}