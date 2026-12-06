import Foundation

public struct ArgRGB: Equatable {
    public var r: Double
    public var g: Double
    public var b: Double
    public init(r: Double, g: Double, b: Double) {
        self.r = r
        self.g = g
        self.b = b
    }
}

public enum MCPColorArg {
    public static func parse(_ value: Any?) -> ArgRGB? {
        guard let value = value else {
            return nil
        }
        
        // Handle string input
        if let stringValue = value as? String {
            return parseString(stringValue)
        }
        
        // Handle dictionary input
        if let dict = value as? [String: Any] {
            return parseDictionary(dict)
        }
        
        // Handle array input
        if let array = value as? [Any] {
            return parseArray(array)
        }
        
        // All other types are invalid
        return nil
    }
    
    private static func parseString(_ text: String) -> ArgRGB? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        var hexString = trimmed
        
        // Remove leading "#"
        if hexString.hasPrefix("#") {
            hexString = String(hexString.dropFirst())
        }
        
        // Check length
        guard hexString.count == 3 || hexString.count == 6 else {
            return nil
        }
        
        var r: UInt8 = 0
        var g: UInt8 = 0
        var b: UInt8 = 0
        
        if hexString.count == 3 {
            // Triple hex format: "f80" -> "ff8800"
            let chars = Array(hexString)
            guard let rVal = UInt8(String(chars[0]) + String(chars[0]), radix: 16) else {
                return nil
            }
            r = rVal
            
            guard let gVal = UInt8(String(chars[1]) + String(chars[1]), radix: 16) else {
                return nil
            }
            g = gVal
            
            guard let bVal = UInt8(String(chars[2]) + String(chars[2]), radix: 16) else {
                return nil
            }
            b = bVal
        } else {
            // Double hex format: "FF8800"
            let chars = Array(hexString)
            guard let rVal = UInt8(String(chars[0...1]), radix: 16) else {
                return nil
            }
            r = rVal
            
            guard let gVal = UInt8(String(chars[2...3]), radix: 16) else {
                return nil
            }
            g = gVal
            
            guard let bVal = UInt8(String(chars[4...5]), radix: 16) else {
                return nil
            }
            b = bVal
        }
        
        return ArgRGB(r: Double(r) / 255, g: Double(g) / 255, b: Double(b) / 255)
    }
    
    private static func parseDictionary(_ dict: [String: Any]) -> ArgRGB? {
        // Check if all required keys are present
        guard dict["r"] != nil && dict["g"] != nil && dict["b"] != nil else {
            return nil
        }
        
        // Extract values and validate they're numbers
        guard let rValue = dict["r"], let gValue = dict["g"], let bValue = dict["b"],
              let r = numberValue(rValue),
              let g = numberValue(gValue),
              let b = numberValue(bValue) else {
            return nil
        }
        
        // Check if values are within valid range (0...1 or 0...255)
        let components = [r, g, b]
        let allInRange0To1 = components.allSatisfy { $0 >= 0 && $0 <= 1 }
        let allInRange0To255 = components.allSatisfy { $0 >= 0 && $0 <= 255 }
        
        // If any value > 1, treat all as 0...255 and divide by 255
        var rNorm = r
        var gNorm = g
        var bNorm = b
        
        if !allInRange0To1 && allInRange0To255 {
            rNorm = r / 255
            gNorm = g / 255
            bNorm = b / 255
        } else if !allInRange0To1 && !allInRange0To255 {
            return nil // Invalid range
        }
        
        // Check final range
        guard rNorm >= 0 && rNorm <= 1 && gNorm >= 0 && gNorm <= 1 && bNorm >= 0 && bNorm <= 1 else {
            return nil
        }
        
        return ArgRGB(r: rNorm, g: gNorm, b: bNorm)
    }
    
    private static func parseArray(_ array: [Any]) -> ArgRGB? {
        // Must have exactly 3 elements
        guard array.count == 3 else {
            return nil
        }
        
        // Extract values and validate they're numbers
        guard let r = numberValue(array[0]),
              let g = numberValue(array[1]),
              let b = numberValue(array[2]) else {
            return nil
        }
        
        // Check if values are within valid range (0...1 or 0...255)
        let components = [r, g, b]
        let allInRange0To1 = components.allSatisfy { $0 >= 0 && $0 <= 1 }
        let allInRange0To255 = components.allSatisfy { $0 >= 0 && $0 <= 255 }
        
        // If any value > 1, treat all as 0...255 and divide by 255
        var rNorm = r
        var gNorm = g
        var bNorm = b
        
        if !allInRange0To1 && allInRange0To255 {
            rNorm = r / 255
            gNorm = g / 255
            bNorm = b / 255
        } else if !allInRange0To1 && !allInRange0To255 {
            return nil // Invalid range
        }
        
        // Check final range
        guard rNorm >= 0 && rNorm <= 1 && gNorm >= 0 && gNorm <= 1 && bNorm >= 0 && bNorm <= 1 else {
            return nil
        }
        
        return ArgRGB(r: rNorm, g: gNorm, b: bNorm)
    }
    
    private static func numberValue(_ value: Any) -> Double? {
        if let intValue = value as? Int {
            return Double(intValue)
        } else if let doubleValue = value as? Double {
            return doubleValue
        }
        return nil
    }
}