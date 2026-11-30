import Foundation

public enum SelectionSummary {
    public static func summary(_ names: [String]) -> String {
        if names.isEmpty { return "Nothing selected" }
        var order: [String] = []
        var numbers: [String: [Int]] = [:]
        var whole: Set<String> = []
        for n in names {
            let digits = String(n.reversed().prefix { $0.isASCII && $0.isNumber }.reversed())
            if digits.isEmpty || Int(digits) == nil {
                if whole.insert(n).inserted { order.append("W" + n) }
                continue
            }
            let prefix = String(n.dropLast(digits.count))
            if numbers[prefix] == nil { order.append("G" + prefix); numbers[prefix] = [] }
            numbers[prefix]!.append(Int(digits)!)
        }
        var items: [String] = []
        for key in order {
            let body = String(key.dropFirst())
            if key.hasPrefix("W") { items.append(body); continue }
            let sorted = Array(Set(numbers[body]!)).sorted()
            var i = 0
            while i < sorted.count {
                var j = i
                while j + 1 < sorted.count && sorted[j + 1] == sorted[j] + 1 { j += 1 }
                items.append(j > i ? body + "\(sorted[i])–\(sorted[j])" : body + "\(sorted[i])")
                i = j + 1
            }
        }
        return items.joined(separator: ", ")
    }
}
