import Foundation

public enum SACNCIDText {
    public static func text(_ bytes: [Int]) -> String? {
        guard bytes.count == 16 else { return nil }
        
        var hexString = ""
        
        for byte in bytes {
            guard byte >= 0 && byte <= 255 else { return nil }
            hexString += String(format: "%02x", byte)
        }
        
        let formattedString = "\(hexString.prefix(8))-\(hexString.dropFirst(8).prefix(4))-\(hexString.dropFirst(12).prefix(4))-\(hexString.dropFirst(16).prefix(4))-\(hexString.dropFirst(20))"
        
        return formattedString
    }
}
