import Foundation

public enum MCPRangeArg {
    public static func parse(_ value: Any?, lo: Double, hi: Double) -> Double? {
        guard let value = value else { return nil }
        
        if value is Bool {
            return nil
        }
        
        if let intValue = value as? Int {
            return Double(intValue)
        }
        
        if let doubleValue = value as? Double {
            return doubleValue
        }
        
        if let stringValue = value as? String {
            if let trimmedValue = Double(stringValue.trimmingCharacters(in: .whitespaces)) {
                return trimmedValue
            }
        }
        
        return nil
    }
    
    public static func error(name: String, lo: Double, hi: Double) -> String {
        func fmt(_ x: Double) -> String {
            if x == x.rounded() && abs(x) < 1e9 {
                return String(Int(x))
            } else {
                return String(x)
            }
        }
        
        return "\(name) must be between \(fmt(lo)) and \(fmt(hi))"
    }
}
