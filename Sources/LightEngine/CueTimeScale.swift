import Foundation

public enum CueTimeScale {
    public static func scale(_ fades: [Double], factor: Double) -> [Double] {
        let adjustedFactor = factor < 0 ? 0 : factor
        return fades.map { fade in
            let result = fade * adjustedFactor
            let rounded = (result * 10).rounded() / 10
            return max(0, rounded)
        }
    }
    
    /// text: "*0.5", "/2", "+1", "-0.5" or a plain number like "3" (set every fade).
    public static func edit(_ fades: [Double], text: String) -> [Double]? {
        let trimmedText = text.trimmingCharacters(in: .whitespaces)
        
        // Check if the text starts with an operator
        if trimmedText.hasPrefix("*") || trimmedText.hasPrefix("/") || trimmedText.hasPrefix("+") || trimmedText.hasPrefix("-") {
            let operatorChar = trimmedText.first!
            let operandString = String(trimmedText.dropFirst().trimmingCharacters(in: .whitespaces))
            
            guard let operand = Double(operandString) else {
                return nil
            }
            
            // Handle division by zero
            if operatorChar == "/" && operand == 0 {
                return nil
            }
            
            return fades.map { fade in
                let result: Double
                switch operatorChar {
                case "*":
                    result = fade * operand
                case "/":
                    result = fade / operand
                case "+":
                    result = fade + operand
                case "-":
                    result = fade - operand
                default:
                    return 0 // This shouldn't happen, but just in case
                }
                
                let rounded = (result * 10).rounded() / 10
                return max(0, rounded)
            }
        } else {
            // Plain number - set all fades to this value
            guard let value = Double(trimmedText), value >= 0 else {
                return nil
            }
            
            return fades.map { _ in
                let rounded = (value * 10).rounded() / 10
                return max(0, rounded)
            }
        }
    }
}