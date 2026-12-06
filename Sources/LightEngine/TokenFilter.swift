import Foundation

public enum TokenFilter {
    public static func fold(_ text: String) -> String {
        return text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil).lowercased().trimmingCharacters(in: .whitespaces)
    }
    
    public static func matches(_ name: String, query: String) -> Bool {
        let foldedQuery = fold(query)
        let words = foldedQuery.components(separatedBy: " ").filter { !$0.isEmpty }
        if words.isEmpty {
            return true
        }
        
        let foldedName = fold(name)
        return words.allSatisfy { foldedName.contains($0) }
    }
    
    public static func filter(_ names: [String], query: String) -> [String] {
        let filteredNames = names.filter { matches($0, query: query) }
        guard !filteredNames.isEmpty else { return filteredNames }
        
        let foldedQuery = fold(query)
        guard !foldedQuery.isEmpty else { return filteredNames }
        
        let firstWord = foldedQuery.components(separatedBy: " ").first!
        let prefixMatches = filteredNames.filter { fold($0).hasPrefix(firstWord) }
        let otherMatches = filteredNames.filter { !fold($0).hasPrefix(firstWord) }
        
        return prefixMatches + otherMatches
    }
}