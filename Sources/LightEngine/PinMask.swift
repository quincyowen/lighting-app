import Foundation

public enum PinMask {
    public static func sanitize(_ input: String, maxLength: Int) -> String {
        let digits = input.filter { $0.isNumber }
        return String(digits.prefix(max(0, maxLength)))
    }
    
    public static func masked(_ pin: String) -> String {
        return String(repeating: "•", count: pin.count)
    }
    
    public static func isComplete(_ pin: String, length: Int) -> Bool {
        return length > 0 && pin.count == length && pin.allSatisfy { $0.isNumber }
    }
}
