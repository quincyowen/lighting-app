import Foundation

public enum ContentTypeJSON {
    public static func mediaType(_ header: String?) -> String? {
        guard let header = header, !header.isEmpty else {
            return nil
        }
        
        let parts = header.components(separatedBy: ";").map { $0.trimmingCharacters(in: .whitespaces) }
        guard let firstPart = parts.first else {
            return nil
        }
        
        return firstPart.lowercased()
    }
    
    public static func isJSON(_ header: String?) -> Bool {
        guard let mediaType = mediaType(header) else {
            return false
        }
        
        return mediaType == "application/json" || (mediaType.hasPrefix("application/") && mediaType.hasSuffix("+json"))
    }
    
    public static func charset(_ header: String?) -> String? {
        guard let header = header else {
            return nil
        }
        
        let parts = header.components(separatedBy: ";").map { $0.trimmingCharacters(in: .whitespaces) }
        for part in parts.dropFirst() {
            if part.lowercased().hasPrefix("charset=") {
                let charset = part.dropFirst("charset=".count).trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                return String(charset.lowercased())
            }
        }
        
        return nil
    }
}
