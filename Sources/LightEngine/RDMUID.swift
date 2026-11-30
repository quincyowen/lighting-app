import Foundation

public enum RDMUID {
    /// [manufacturer, device]
    public static func parse(_ text: String) -> [Int]?
    {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        let components = trimmed.components(separatedBy: ":")
        
        // Must have exactly 2 parts
        guard components.count == 2 else {
            return nil
        }
        
        let manufacturerPart = components[0]
        let devicePart = components[1]
        
        // Check part lengths
        guard manufacturerPart.count == 4 && devicePart.count == 8 else {
            return nil
        }
        
        // Check if all characters are valid hex digits
        let hexSet = CharacterSet(charactersIn: "0123456789abcdefABCDEF")
        guard manufacturerPart.rangeOfCharacter(from: hexSet.inverted) == nil &&
              devicePart.rangeOfCharacter(from: hexSet.inverted) == nil else {
            return nil
        }
        
        // Parse hex values
        guard let manufacturer = Int(manufacturerPart, radix: 16),
              let device = Int(devicePart, radix: 16) else {
            return nil
        }
        
        return [manufacturer, device]
    }
    
    public static func format(manufacturer: Int, device: Int) -> String?
    {
        // Check ranges
        guard (0...0xFFFF).contains(manufacturer),
              (0...0xFFFFFFFF).contains(device) else {
            return nil
        }
        
        // Format with zero-padding
        return String(format: "%04X:%08X", manufacturer, device)
    }
    
    public static func isBroadcast(_ text: String) -> Bool
    {
        guard let parts = parse(text),
              parts.count == 2 else {
            return false
        }
        
        let manufacturer = parts[0]
        let device = parts[1]
        
        // Broadcast UID has device == 0xFFFFFFFF
        return device == 0xFFFFFFFF
    }
}