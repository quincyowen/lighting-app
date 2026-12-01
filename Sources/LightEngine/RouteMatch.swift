import Foundation

public enum RouteMatch {
    /// Parameters when `path` matches `pattern`, otherwise nil. A match without parameters returns [:].
    public static func match(pattern: String, path: String) -> [String: String]?
    {
        // Drop everything from the first "?" in path
        let cleanPath = path.split(separator: "?").first.map { String($0) } ?? path
        
        // Split pattern and path on "/" and drop empty pieces
        let patternParts = pattern.split(separator: "/").compactMap { $0.isEmpty ? nil : $0 }
        let pathParts = cleanPath.split(separator: "/").compactMap { $0.isEmpty ? nil : $0 }
        
        // Check if we have a wildcard at the end
        let hasWildcard = patternParts.last?.description == "*"
        
        // If we have a wildcard, remove it from the pattern parts for comparison
        let normalizedPatternParts = hasWildcard ? Array(patternParts.dropLast()) : patternParts
        
        // If no wildcard and different number of parts, it's not a match
        if !hasWildcard && patternParts.count != pathParts.count {
            return nil
        }
        
        // If we have a wildcard and the pattern has more parts than path, it's not a match
        if hasWildcard && normalizedPatternParts.count > pathParts.count {
            return nil
        }
        
        var result: [String: String] = [:]
        
        // Check each part for matches
        let comparisonCount = min(normalizedPatternParts.count, pathParts.count)
        
        for i in 0..<comparisonCount {
            let patternPart = normalizedPatternParts[i]
            let pathPart = pathParts[i]
            
            if patternPart.hasPrefix(":") {
                // This is a parameter part
                let paramName = String(patternPart.dropFirst())
                result[paramName] = pathPart.removingPercentEncoding ?? String(pathPart)
            } else if patternPart != pathPart {
                // This is a literal part and doesn't match
                return nil
            }
        }
        
        // Handle wildcard matching
        if hasWildcard {
            let remainingPathParts = pathParts.dropFirst(normalizedPatternParts.count)
            if remainingPathParts.isEmpty {
                return nil
            }
            let wildcardValue = remainingPathParts.joined(separator: "/")
            result["*"] = wildcardValue.removingPercentEncoding ?? wildcardValue
        }
        
        return result
    }
}