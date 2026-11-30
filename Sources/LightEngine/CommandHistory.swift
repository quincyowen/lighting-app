import Foundation

public struct CommandHistory {
    public private(set) var entries: [String]
    public init(limit: Int) {
        self.entries = []
        self.limit = max(1, limit)
        self.cursor = nil
        self.savedDraft = ""
    }
    
    private let limit: Int
    private var cursor: Int?
    private var savedDraft: String
    
    public mutating func add(_ command: String) {
        let trimmed = command.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return
        }
        
        if !entries.isEmpty && entries[entries.count - 1] == trimmed {
            return
        }
        
        entries.append(trimmed)
        while entries.count > limit {
            entries.removeFirst()
        }
        
        cursor = nil
        savedDraft = ""
    }
    
    /// Up arrow. draft is what is typed now; it is saved on the first step back.
    public mutating func previous(draft: String) -> String? {
        if entries.isEmpty {
            return nil
        }
        
        if cursor == nil {
            savedDraft = draft
            cursor = entries.count - 1
        } else if cursor! > 0 {
            cursor! -= 1
        }
        
        return entries[cursor!]
    }
    
    /// Down arrow.
    public mutating func next() -> String? {
        if cursor == nil {
            return nil
        }
        
        if cursor! < entries.count - 1 {
            cursor! += 1
            return entries[cursor!]
        } else {
            cursor = nil
            return savedDraft
        }
    }
}