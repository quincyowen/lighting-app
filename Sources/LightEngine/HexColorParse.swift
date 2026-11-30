import Foundation

public enum HexColorParse {
    /// [r, g, b] in 0...255
    public static func parse(_ text: String) -> [Int]? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        if trimmed.hasPrefix("rgb(") && trimmed.hasSuffix(")") {
            let rgbContent = String(trimmed.dropFirst(4).dropLast())
            let components = rgbContent.components(separatedBy: ",")
            
            guard components.count == 3 else { return nil }
            
            var values: [Int] = []
            for component in components {
                let trimmedComponent = component.trimmingCharacters(in: .whitespacesAndNewlines)
                guard let value = Int(trimmedComponent),
                      value >= 0 && value <= 255 else {
                    return nil
                }
                values.append(value)
            }
            
            return values
        } else {
            var hexString = trimmed
            if hexString.hasPrefix("#") {
                hexString.removeFirst()
            }
            
            guard hexString.count == 3 || hexString.count == 6 else { return nil }
            
            // Check if all characters are valid hex digits
            let validHexChars = CharacterSet(charactersIn: "0123456789abcdef")
            guard hexString.rangeOfCharacter(from: validHexChars.inverted) == nil else {
                return nil
            }
            
            if hexString.count == 3 {
                // Expand 3-digit hex to 6-digit
                hexString = hexString.map { String(repeating: String($0), count: 2) }.joined()
            }
            
            // Convert to RGB values
            var rgbValues: [Int] = []
            for i in stride(from: 0, to: hexString.count, by: 2) {
                let startIndex = hexString.index(hexString.startIndex, offsetBy: i)
                let endIndex = hexString.index(startIndex, offsetBy: 2)
                let hexPair = String(hexString[startIndex..<endIndex])
                guard let value = Int(hexPair, radix: 16) else { return nil }
                rgbValues.append(value)
            }
            
            return rgbValues
        }
    }
    
    public static func hex(_ rgb: [Int]) -> String {
        guard rgb.count == 3 else { return "#000000" }
        
        let r = max(0, min(255, rgb[0]))
        let g = max(0, min(255, rgb[1]))
        let b = max(0, min(255, rgb[2]))
        
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}