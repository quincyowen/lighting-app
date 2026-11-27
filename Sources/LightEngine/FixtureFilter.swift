import Foundation

public enum FixtureFilter {
    public static func matches(query: String, name: String, type: String, universe: Int, address: Int) -> Bool {
        let tokens = query.lowercased().split(whereSeparator: { $0 == " " }).map(String.init)
        
        // No tokens -> match all
        if tokens.isEmpty {
            return true
        }
        
        // Every token must match (AND)
        for token in tokens {
            if token.hasPrefix("u:") {
                // Check if the rest is an Int equal to universe
                let rest = String(token.dropFirst(2))
                guard let universeFilter = Int(rest) else {
                    return false
                }
                if universeFilter != universe {
                    return false
                }
            } else if token.hasPrefix("@") {
                // Check if the rest is an Int equal to address
                let rest = String(token.dropFirst(1))
                guard let addressFilter = Int(rest) else {
                    return false
                }
                if addressFilter != address {
                    return false
                }
            } else if token.hasPrefix("type:") {
                // Check if type.lowercased() contains the rest
                let rest = String(token.dropFirst(5))
                if !type.lowercased().contains(rest) {
                    return false
                }
            } else {
                // Check if name.lowercased() contains the token OR type.lowercased() contains the token
                if !name.lowercased().contains(token) && !type.lowercased().contains(token) {
                    return false
                }
            }
        }
        
        return true
    }
}