import Foundation

public enum QueryStringParse {
    public static func parse(_ query: String) -> [String: String] {
        var result: [String: String] = [:]
        
        // Drop one leading "?" if present
        let cleanedQuery = query.hasPrefix("?") ? String(query.dropFirst()) : query
        
        // Split on "&" and skip empty pieces
        let pieces = cleanedQuery.components(separatedBy: "&").filter { !$0.isEmpty }
        
        for piece in pieces {
            if let equalsIndex = piece.firstIndex(of: "=") {
                let key = String(piece[..<equalsIndex])
                let value = String(piece[piece.index(after: equalsIndex)...])
                
                // Decode both: replace "+" with " ", then removingPercentEncoding
                let decodedKey = key.replacingOccurrences(of: "+", with: " ").removingPercentEncoding ?? key
                let decodedValue = value.replacingOccurrences(of: "+", with: " ").removingPercentEncoding ?? value
                
                // Skip pieces whose decoded key is empty
                if !decodedKey.isEmpty {
                    result[decodedKey] = decodedValue
                }
            } else {
                // If there is no "=", treat the whole piece as a key with an empty value
                let decodedKey = piece.replacingOccurrences(of: "+", with: " ").removingPercentEncoding ?? piece
                if !decodedKey.isEmpty {
                    result[decodedKey] = ""
                }
            }
        }
        
        return result
    }
}
