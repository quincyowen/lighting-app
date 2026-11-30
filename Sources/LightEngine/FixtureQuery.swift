import Foundation

public struct FixtureRow: Equatable {
    public var id: Int
    public var name: String
    public var type: String
    public var universe: Int
    public init(id: Int, name: String, type: String, universe: Int) {
        self.id = id
        self.name = name
        self.type = type
        self.universe = universe
    }
}

public enum FixtureQuery {
    /// Matching IDs in input order.
    public static func filter(_ rows: [FixtureRow], query: String) -> [Int] {
        // Split query into tokens, filtering out empty ones
        let tokens = query.split(separator: " ").map { String($0).lowercased() }.filter { !$0.isEmpty }
        
        guard !tokens.isEmpty else {
            return rows.map { $0.id }
        }
        
        var matchingRows = rows
        
        for token in tokens {
            matchingRows = matchingRows.filter { row in
                if token.hasPrefix("u:") {
                    // Check universe filter
                    let universePart = String(token.dropFirst(2))
                    guard let universeValue = Int(universePart) else {
                        return false
                    }
                    return row.universe == universeValue
                } else if token.hasPrefix("type:") {
                    // Check type filter
                    let typePart = String(token.dropFirst(5))
                    return row.type.lowercased().contains(typePart)
                } else if let dashIndex = token.firstIndex(of: "-") {
                    // Check ID range
                    let firstString = String(token[..<dashIndex])
                    let secondString = String(token[token.index(after: dashIndex)...])
                    
                    if let first = Int(firstString), let second = Int(secondString) {
                        let minId = min(first, second)
                        let maxId = max(first, second)
                        return row.id >= minId && row.id <= maxId
                    } else {
                        return false
                    }
                } else if let id = Int(token) {
                    // Check exact ID match
                    return row.id == id
                } else {
                    // Check name or type contains token
                    return row.name.lowercased().contains(token) || row.type.lowercased().contains(token)
                }
            }
        }
        
        return matchingRows.map { $0.id }
    }
}