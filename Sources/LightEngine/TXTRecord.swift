import Foundation

public enum TXTRecord {
    public static func encode(_ pairs: [(key: String, value: String?)]) -> [UInt8] {
        var result: [UInt8] = []
        
        for (key, value) in pairs {
            // Skip if key is empty or contains "="
            guard !key.isEmpty && !key.contains("=") else {
                continue
            }
            
            // Create the entry text
            let entryText = value != nil ? "\(key)=\(value!)" : key
            
            // Get UTF-8 bytes and limit to 255 bytes
            let utf8Bytes = Array(entryText.utf8)
            let limitedBytes = Array(utf8Bytes.prefix(255))
            
            // Add length byte followed by the bytes
            result.append(UInt8(limitedBytes.count))
            result.append(contentsOf: limitedBytes)
        }
        
        // If nothing was written, return [0] as per RFC 6763
        if result.isEmpty {
            return [0]
        }
        
        return result
    }
    
    public static func decode(_ bytes: [UInt8]) -> [String: String]? {
        var result: [String: String] = [:]
        var index = 0
        
        while index < bytes.count {
            // Read length byte
            guard index < bytes.count else { return nil }
            let length = Int(bytes[index])
            index += 1
            
            // Check if we have enough bytes for the string
            guard index + length <= bytes.count else { return nil }
            
            // Extract the string bytes
            let stringBytes = Array(bytes[index..<(index + length)])
            index += length
            
            // Convert to UTF-8 string
            guard let entryString = String(data: Data(stringBytes), encoding: .utf8) else {
                return nil
            }
            
            // Skip if empty or starts with "="
            guard !entryString.isEmpty && !entryString.hasPrefix("=") else {
                continue
            }
            
            // Split at first "=" to get key and value
            let components = entryString.split(separator: "=", maxSplits: 1)
            let key = String(components[0]).lowercased()
            let value = components.count > 1 ? String(components[1]) : ""
            
            // Only add the first occurrence of a key
            if !result.keys.contains(key) {
                result[key] = value
            }
        }
        
        return result
    }
}