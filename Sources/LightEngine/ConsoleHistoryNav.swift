import Foundation

public struct ConsoleHistoryNav {
    public private(set) var entries: [String]
    public private(set) var position: Int?
    public private(set) var draft: String
    public let limit: Int
    
    public init(limit: Int) {
        self.entries = []
        self.position = nil
        self.draft = ""
        self.limit = max(limit, 1)
    }
    
    public mutating func submit(_ line: String) {
        let t = line.trimmingCharacters(in: .whitespacesAndNewlines)
        position = nil
        draft = ""
        
        if t.isEmpty {
            return
        }
        
        if entries.last == t {
            return
        }
        
        entries.append(t)
        
        if entries.count > limit {
            entries.removeFirst()
        }
    }
    
    public mutating func up(current: String) -> String {
        if entries.isEmpty {
            return current
        }
        
        if position == nil {
            draft = current
            position = entries.count - 1
        } else if position! > 0 {
            position! -= 1
        }
        
        return entries[position!]
    }
    
    public mutating func down() -> String {
        if position == nil {
            return draft
        }
        
        if position! < entries.count - 1 {
            position! += 1
            return entries[position!]
        } else {
            position = nil
            return draft
        }
    }
}