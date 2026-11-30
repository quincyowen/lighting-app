import Foundation

public enum IntensityText {
    public static func text(_ level: Double) -> String {
        let clampedLevel = max(0, min(1, level))
        let percentage = Int((clampedLevel * 100).rounded())
        return percentage >= 100 ? "FL" : "\(percentage)"
    }
    
    public static func parse(_ text: String) -> Double? {
        let trimmedText = text.trimmingCharacters(in: .whitespaces)
        let lowercasedText = trimmedText.lowercased()
        
        if lowercasedText == "fl" {
            return 1
        } else if let number = Int(lowercasedText), number >= 0, number <= 100 {
            return Double(number) / 100
        } else {
            return nil
        }
    }
}
