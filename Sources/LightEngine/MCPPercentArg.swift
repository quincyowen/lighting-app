import Foundation

public enum MCPPercentArg {
    public static func parse(_ value: Any?) -> Double? {
        guard let value = value else {
            return nil
        }
        
        if value is Bool {
            return nil
        }
        
        var n: Double?
        var isPercent = false
        
        if let intValue = value as? Int {
            n = Double(intValue)
            isPercent = intValue > 1
        } else if let doubleValue = value as? Double {
            n = doubleValue
            isPercent = doubleValue > 1
        } else if let stringValue = value as? String {
            let trimmed = stringValue.trimmingCharacters(in: .whitespaces)
            if trimmed.hasSuffix("%") {
                let percentValue = String(trimmed.dropLast()).trimmingCharacters(in: .whitespaces)
                n = Double(percentValue)
                isPercent = true
            } else {
                n = Double(trimmed)
                isPercent = n ?? 0 > 1
            }
        } else {
            return nil
        }
        
        guard let number = n, number.isFinite, number >= 0 else {
            return nil
        }
        
        let v = isPercent ? number / 100 : number
        return min(v, 1)
    }
}
