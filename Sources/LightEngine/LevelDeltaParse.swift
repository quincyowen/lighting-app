import Foundation

public enum LevelDeltaParse {
    public static func apply(_ text: String, to current: Double) -> Double? {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        if trimmedText.isEmpty {
            return nil
        }
        
        let processedText: String
        if trimmedText.hasSuffix("%") {
            processedText = String(trimmedText.dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            processedText = trimmedText
        }
        
        if processedText == "full" || processedText == "fl" {
            return 100
        } else if processedText == "out" || processedText == "zero" {
            return 0
        } else if processedText == "++" {
            return min(max(current + 10, 0), 100)
        } else if processedText == "--" {
            return min(max(current - 10, 0), 100)
        } else if processedText.hasPrefix("+") || processedText.hasPrefix("-") {
            let sign = processedText.prefix(1)
            let valueText = String(processedText.dropFirst()).trimmingCharacters(in: .whitespacesAndNewlines)
            
            guard let value = Double(valueText) else {
                return nil
            }
            
            return min(max(current + (sign == "+" ? value : -value), 0), 100)
        } else {
            guard let absoluteValue = Double(processedText) else {
                return nil
            }
            
            return min(max(absoluteValue, 0), 100)
        }
    }
}
