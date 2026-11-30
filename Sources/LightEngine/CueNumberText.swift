import Foundation

public enum CueNumberText {
    public static func text(_ number: Double) -> String {
        let roundedNumber = (number * 1000).rounded() / 1000
        var formattedString = String(format: "%.3f", roundedNumber)
        
        // Remove trailing zeros
        if let range = formattedString.range(of: "0+$", options: .regularExpression) {
            formattedString.removeSubrange(range)
        }
        
        // Remove trailing dot if present
        if formattedString.hasSuffix(".") {
            formattedString.removeLast()
        }
        
        // Handle "-0" case
        if formattedString == "-0" {
            return "0"
        }
        
        return formattedString
    }
}
