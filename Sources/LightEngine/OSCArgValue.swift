import Foundation

public enum OSCArgValue {
    public static func double(_ argument: OSCArgument) -> Double? {
        switch argument {
        case .int(let value):
            return Double(value)
        case .float(let value):
            return value
        case .bool(let value):
            return value ? 1 : 0
        case .string(let value):
            return Double(value.trimmingCharacters(in: .whitespaces))
        }
    }

    public static func bool(_ argument: OSCArgument) -> Bool? {
        switch argument {
        case .bool(let value):
            return value
        case .int(let value):
            return value != 0
        case .float(let value):
            return value >= 0.5
        case .string(let value):
            let trimmedValue = value.trimmingCharacters(in: .whitespaces).lowercased()
            if ["true", "on", "yes", "1"].contains(trimmedValue) {
                return true
            } else if ["false", "off", "no", "0"].contains(trimmedValue) {
                return false
            } else {
                return nil
            }
        }
    }
}
