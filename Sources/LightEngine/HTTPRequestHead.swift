import Foundation

public enum HTTPRequestHead {
    public struct Request: Equatable {
        public var method: String
        public var path: String
        public var query: [String: String]
        /// Header names lowercased.
        public var headers: [String: String]
        public var contentLength: Int
        public init(method: String, path: String, query: [String: String], headers: [String: String], contentLength: Int) {
            self.method = method
            self.path = path
            self.query = query
            self.headers = headers
            self.contentLength = contentLength
        }
    }
    /// Index just past the first \"\r\n\r\n\", or nil if the head is not complete yet.
    public static func headerEnd(_ bytes: [UInt8]) -> Int? {
        guard bytes.count >= 4 else { return nil }
        
        for i in 0...(bytes.count - 4) {
            if bytes[i] == 13 && bytes[i+1] == 10 && bytes[i+2] == 13 && bytes[i+3] == 10 {
                return i + 4
            }
        }
        return nil
    }
    
    public static func parse(_ head: String) -> Request? {
        let lines = head.components(separatedBy: "\r\n")
        
        // Parse first line
        guard lines.count > 0 else { return nil }
        let firstLineComponents = lines[0].components(separatedBy: " ").filter { !$0.isEmpty }
        guard firstLineComponents.count == 3 else { return nil }
        
        let method = firstLineComponents[0]
        let target = firstLineComponents[1]
        let version = firstLineComponents[2]
        
        // Check HTTP version
        guard version.hasPrefix("HTTP/1.") else { return nil }
        
        // Validate method - must be non-empty and all ASCII letters
        guard !method.isEmpty else { return nil }
        for char in method {
            let asciiValue = Int(char.asciiValue!)
            if asciiValue < 33 || asciiValue > 126 || !char.isLetter {
                return nil
            }
        }
        
        // Parse target into path and query
        let path: String
        let query: [String: String]
        
        if let queryIndex = target.firstIndex(of: "?") {
            let pathPart = String(target[..<queryIndex])
            path = percentDecode(pathPart)
            
            let queryString = String(target[target.index(after: queryIndex)...])
            var queryParams: [String: String] = [:]
            
            for param in queryString.components(separatedBy: "&") {
                if let equalIndex = param.firstIndex(of: "=") {
                    let key = String(param[..<equalIndex])
                    let value = String(param[param.index(after: equalIndex)...])
                    let decodedKey = percentDecode(key.replacingOccurrences(of: "+", with: " "))
                    let decodedValue = percentDecode(value.replacingOccurrences(of: "+", with: " "))
                    if !decodedKey.isEmpty {
                        queryParams[decodedKey] = decodedValue
                    }
                } else {
                    // No equals sign, key without value
                    let decodedKey = percentDecode(param.replacingOccurrences(of: "+", with: " "))
                    if !decodedKey.isEmpty {
                        queryParams[decodedKey] = ""
                    }
                }
            }
            query = queryParams
        } else {
            path = percentDecode(target)
            query = [:]
        }
        
        // Parse headers
        var headers: [String: String] = [:]
        var i = 1
        while i < lines.count && !lines[i].isEmpty {
            if let colonIndex = lines[i].firstIndex(of: ":") {
                let key = String(lines[i][..<colonIndex]).trimmingCharacters(in: .whitespaces)
                let value = String(lines[i][lines[i].index(after: colonIndex)...]).trimmingCharacters(in: .whitespaces)
                
                if !key.isEmpty {
                    headers[key.lowercased()] = value
                }
            }
            i += 1
        }
        
        // Calculate content length
        let contentLength = max(0, Int(headers["content-length"] ?? "") ?? 0)
        
        return Request(
            method: method.uppercased(),
            path: path,
            query: query,
            headers: headers,
            contentLength: contentLength
        )
    }
    
    public static func percentDecode(_ text: String) -> String {
        return text.removingPercentEncoding ?? text
    }
}