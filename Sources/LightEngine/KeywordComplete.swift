import Foundation

public enum KeywordComplete {
    public static func complete(_ input: String, keywords: [String]) -> String {
        let head: String
        let prefix: String
        
        if let lastSpaceIndex = input.lastIndex(of: " ") {
            head = String(input[...lastSpaceIndex])
            prefix = String(input[input.index(after: lastSpaceIndex)...])
        } else {
            head = ""
            prefix = input
        }
        
        let matches = keywords.filter { $0.lowercased().hasPrefix(prefix.lowercased()) }
        
        // Remove duplicates case-insensitively, keeping first occurrence
        var seen: Set<String> = []
        let uniqueMatches = matches.filter {
            let lower = $0.lowercased()
            if seen.contains(lower) {
                return false
            } else {
                seen.insert(lower)
                return true
            }
        }
        
        // Sort by original order (maintaining the order from keywords array)
        let sortedMatches = uniqueMatches.sorted { 
            matches.firstIndex(of: $0)! < matches.firstIndex(of: $1)!
        }
        
        if prefix.isEmpty || sortedMatches.isEmpty {
            return input
        }
        
        if sortedMatches.count == 1 {
            return head + sortedMatches[0] + " "
        }
        
        // Find longest common prefix (case-insensitive) of all matches, using first match's characters
        let firstMatch = sortedMatches[0]
        let prefixChars = Array(firstMatch.lowercased())
        var lcpLength = prefixChars.count
        
        for match in sortedMatches.dropFirst() {
            let matchChars = Array(match.lowercased())
            var i = 0
            while i < min(prefixChars.count, matchChars.count) && prefixChars[i] == matchChars[i] {
                i += 1
            }
            lcpLength = min(lcpLength, i)
        }
        
        let lcp = String(prefixChars[..<lcpLength])
        
        if lcp.count > prefix.count {
            return head + String(sortedMatches[0].prefix(lcp.count))
        } else {
            return input
        }
    }
    
    public static func candidates(_ input: String, keywords: [String]) -> [String] {
        let prefix: String
        
        // If there's a trailing space, we're at the end of a word and should return empty array
        if input.hasSuffix(" ") {
            return []
        }
        
        if let lastSpaceIndex = input.lastIndex(of: " ") {
            prefix = String(input[input.index(after: lastSpaceIndex)...])
        } else {
            prefix = input
        }
        
        let matches = keywords.filter { $0.lowercased().hasPrefix(prefix.lowercased()) }
        
        // Remove duplicates case-insensitively, keeping first occurrence
        var seen: Set<String> = []
        let uniqueMatches = matches.filter {
            let lower = $0.lowercased()
            if seen.contains(lower) {
                return false
            } else {
                seen.insert(lower)
                return true
            }
        }
        
        // Sort by lowercase value as required by the specification
        return uniqueMatches.sorted { $0.lowercased() < $1.lowercased() }
    }
}