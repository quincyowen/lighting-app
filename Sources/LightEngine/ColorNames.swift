import Foundation

public enum ColorNames {
    public static let table: [(name: String, hex: String)] = [
        ("Red", "ff0000"),
        ("Orange", "ff8000"),
        ("Yellow", "ffff00"),
        ("Green", "00ff00"),
        ("Cyan", "00ffff"),
        ("Blue", "0000ff"),
        ("Purple", "8000ff"),
        ("Magenta", "ff00ff"),
        ("Pink", "ff80c0"),
        ("White", "ffffff"),
        ("Warm White", "ffd8a0"),
        ("Black", "000000")
    ]
    
    public static func nearest(hex: String) -> String? {
        // Drop leading "#" if present and convert to lowercase
        var cleanHex = hex
        if cleanHex.hasPrefix("#") {
            cleanHex = String(cleanHex.dropFirst())
        }
        cleanHex = cleanHex.lowercased()
        
        // Must be exactly 6 hex digits
        guard cleanHex.count == 6 else {
            return nil
        }
        
        // Check if all characters are valid hex digits
        let validHexChars = CharacterSet(charactersIn: "0123456789abcdef")
        guard cleanHex.rangeOfCharacter(from: validHexChars.inverted) == nil else {
            return nil
        }
        
        // Parse r, g, b as 0...255 Ints
        let r = Int(cleanHex[..<cleanHex.index(cleanHex.startIndex, offsetBy: 2)], radix: 16)!
        let g = Int(cleanHex[cleanHex.index(cleanHex.startIndex, offsetBy: 2)..<cleanHex.index(cleanHex.startIndex, offsetBy: 4)], radix: 16)!
        let b = Int(cleanHex[cleanHex.index(cleanHex.startIndex, offsetBy: 4)...], radix: 16)!
        
        // Find the table entry with smallest squared distance
        var minDistance = Int.max
        var resultName: String?
        
        for (name, hex) in table {
            let rTable = Int(hex[..<hex.index(hex.startIndex, offsetBy: 2)], radix: 16)!
            let gTable = Int(hex[cleanHex.index(hex.startIndex, offsetBy: 2)..<hex.index(hex.startIndex, offsetBy: 4)], radix: 16)!
            let bTable = Int(hex[hex.index(hex.startIndex, offsetBy: 4)...], radix: 16)!
            
            let dr = r - rTable
            let dg = g - gTable
            let db = b - bTable
            
            let distance = dr * dr + dg * dg + db * db
            
            if distance < minDistance {
                minDistance = distance
                resultName = name
            }
        }
        
        return resultName
    }
}