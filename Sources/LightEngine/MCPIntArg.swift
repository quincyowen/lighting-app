import Foundation

public enum MCPIntArg {
    public static func parse(_ value: Any?) -> Int? {
        guard let value = value else {
            return nil
        }
        
        if value is Bool {
            return nil
        }
        
        if let intValue = value as? Int {
            return intValue
        }
        
        if let doubleValue = value as? Double {
            if doubleValue.isFinite && doubleValue == doubleValue.rounded() && abs(doubleValue) < 1e15 {
                return Int(doubleValue)
            }
            return nil
        }
        
        if let stringValue = value as? String {
            let trimmedValue = stringValue.trimmingCharacters(in: .whitespaces)
            if let intValue = Int(trimmedValue) {
                return intValue
            }
            return nil
        }
        
        return nil
    }
}
