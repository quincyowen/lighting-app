import Foundation

public enum ArgSchema {
    public enum Kind: String { case string, number, integer, boolean, array, object }
    public struct Field {
        public var name: String
        public var kind: Kind
        public var required: Bool
        public var minimum: Double?
        public var maximum: Double?
        public var allowed: [String]?
        public init(name: String, kind: Kind, required: Bool = false, minimum: Double? = nil, maximum: Double? = nil, allowed: [String]? = nil) {
            self.name = name
            self.kind = kind
            self.required = required
            self.minimum = minimum
            self.maximum = maximum
            self.allowed = allowed
        }
    }
    
    public static func validate(_ args: [String: Any], fields: [Field], allowExtra: Bool = false) -> [String] {
        var errors: [String] = []
        
        // Check each field in order
        for field in fields {
            guard let value = args[field.name] else {
                if field.required {
                    errors.append("missing \(field.name)")
                }
                continue
            }
            
            // Type check
            switch field.kind {
            case .string:
                if !(value is String) {
                    errors.append("\(field.name) must be string")
                    continue
                }
            case .number:
                if !(value is Int) && !(value is Double) {
                    errors.append("\(field.name) must be number")
                    continue
                }
            case .integer:
                if !(value is Int) {
                    errors.append("\(field.name) must be integer")
                    continue
                }
            case .boolean:
                if !(value is Bool) {
                    errors.append("\(field.name) must be boolean")
                    continue
                }
            case .array:
                if !(value is [Any]) {
                    errors.append("\(field.name) must be array")
                    continue
                }
            case .object:
                if !(value is [String: Any]) {
                    errors.append("\(field.name) must be object")
                    continue
                }
            }
            
            // Value range checks for numbers and integers
            if field.kind == .number || field.kind == .integer {
                let doubleValue: Double
                
                if let intValue = value as? Int {
                    doubleValue = Double(intValue)
                } else if let doubleValueFromAny = value as? Double {
                    doubleValue = doubleValueFromAny
                } else {
                    // This shouldn't happen due to type checking above, but just in case
                    continue
                }
                
                if let min = field.minimum, doubleValue < min {
                    errors.append("\(field.name) must be >= \(String(format: "%g", min))")
                }
                
                if let max = field.maximum, doubleValue > max {
                    errors.append("\(field.name) must be <= \(String(format: "%g", max))")
                }
            }
            
            // Allowed values check for strings
            if field.kind == .string, let allowed = field.allowed {
                if let stringValue = value as? String, !allowed.contains(stringValue) {
                    errors.append("\(field.name) must be one of \(allowed.joined(separator: ", "))")
                }
            }
        }
        
        // Check for unknown fields
        if !allowExtra {
            let fieldNames = Set(fields.map { $0.name })
            let argsKeys = Set(args.keys).sorted()
            
            for key in argsKeys {
                if !fieldNames.contains(key) {
                    errors.append("unknown \(key)")
                }
            }
        }
        
        return errors
    }
}