import Foundation

public enum DecimalEntry {
    public static func parse(_ text: String) -> Double? {
        let t = text.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return nil }
        
        let t = t.replacingOccurrences(of: ",", with: ".")
        let chars = Array(t)
        
        var hasDigit = false
        var hasDecimal = false
        
        for i in chars.indices {
            let ch = chars[i]
            if ch == "-" {
                guard i == 0 else { return nil }
            } else if ch == "." {
                guard !hasDecimal else { return nil }
                hasDecimal = true
            } else if ch.isNumber {
                hasDigit = true
            } else {
                return nil
            }
        }
        
        guard hasDigit else { return nil }
        
        return Double(t)
    }
}
