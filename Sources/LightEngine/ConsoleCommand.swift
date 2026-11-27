import Foundation

public struct ConsoleSelection: Equatable {
    public var ids: [Int]
    public var level: Double?
    public init(ids: [Int], level: Double?) { self.ids = ids; self.level = level }
}

public enum ConsoleCommand {
    public static func parse(_ text: String) -> ConsoleSelection? {
        let tokens = text.lowercased().split(whereSeparator: { $0 == " " }).map(String.init)
        if tokens.isEmpty { return nil }
        
        guard let first = Int(tokens[0]) else { return nil }
        var ids = [first]
        var last = first
        var i = 1
        var level: Double?
        
        func add(_ n: Int) {
            if !ids.contains(n) {
                ids.append(n)
            }
        }
        
        while i < tokens.count {
            let token = tokens[i]
            switch token {
            case "thru":
                guard i + 1 < tokens.count,
                      let m = Int(tokens[i + 1]) else { return nil }
                if m > last {
                    for n in (last + 1)...m {
                        add(n)
                    }
                } else if m < last {
                    for n in stride(from: last - 1, through: m, by: -1) {
                        add(n)
                    }
                }
                last = m
                i += 2
                
            case "+":
                guard i + 1 < tokens.count,
                      let n = Int(tokens[i + 1]) else { return nil }
                add(n)
                last = n
                i += 2
                
            case "-":
                guard i + 1 < tokens.count,
                      let n = Int(tokens[i + 1]) else { return nil }
                ids.removeAll { $0 == n }
                last = n
                i += 2
                
            case "at":
                guard i + 1 < tokens.count else { return nil }
                let valueToken = tokens[i + 1]
                let value: Double
                if valueToken == "full" {
                    value = 100
                } else {
                    guard let v = Double(valueToken) else { return nil }
                    value = v
                }
                level = min(1, max(0, value / 100))
                // "at" plus its value must be the last two tokens
                if i + 2 != tokens.count {
                    return nil
                }
                i += 2
                
            default:
                return nil
            }
        }
        
        return ConsoleSelection(ids: ids, level: level)
    }
}