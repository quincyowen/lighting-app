import Foundation

public struct LibraryEntry: Equatable {
    public var manufacturer: String
    public var model: String
    public init(manufacturer: String, model: String) {
        self.manufacturer = manufacturer
        self.model = model
    }
}

public enum LibraryQuery {
    public static func search(_ entries: [LibraryEntry], query: String) -> [LibraryEntry] {
        let tokens = query.lowercased().split(separator: " ").compactMap { token in
            token.isEmpty ? nil : String(token)
        }
        
        // If no tokens, return all entries unchanged
        if tokens.isEmpty {
            return entries
        }
        
        var scoredEntries: [(entry: LibraryEntry, score: Int)] = []
        
        for entry in entries {
            let hay = "\(entry.manufacturer) \(entry.model)".lowercased()
            let words = hay.split(separator: " ").flatMap { word in
                word.split(separator: "-").compactMap { part in
                    part.isEmpty ? nil : String(part)
                }
            }
            
            // Check if all tokens match
            var matches = true
            var score = 0
            
            for token in tokens {
                let found = words.contains { word in
                    word.contains(token)
                }
                
                if !found {
                    matches = false
                    break
                }
                
                // Calculate score: 2 if some word has prefix, else 1
                let hasPrefix = words.contains { word in
                    word.hasPrefix(token)
                }
                
                score += hasPrefix ? 2 : 1
            }
            
            if matches {
                scoredEntries.append((entry: entry, score: score))
            }
        }
        
        // Sort by score descending, then manufacturer ascending, then model ascending
        return scoredEntries.sorted { entry1, entry2 in
            if entry1.score != entry2.score {
                return entry1.score > entry2.score
            }
            
            let man1 = entry1.entry.manufacturer.lowercased()
            let man2 = entry2.entry.manufacturer.lowercased()
            
            if man1 != man2 {
                return man1 < man2
            }
            
            let model1 = entry1.entry.model.lowercased()
            let model2 = entry2.entry.model.lowercased()
            
            return model1 < model2
        }.map { $0.entry }
    }
}