import Foundation

public enum SelectionSummary {
    public static func summary(_ names: [String]) -> String {
        if names.isEmpty {
            return "Nothing selected"
        }
        
        var groups: [String: [Int]] = [:]
        
        for name in names {
            if let range = name.rangeOfCharacter(from: CharacterSet.decimalDigits.inverted, options: .backwards) {
                let prefix = String(name[..<range])
                let numberString = String(name[range...])
                if let number = Int(numberString) {
                    groups[prefix, default: []].append(number)
                } else {
                    groups[name, default: []].append(0)
                }
            } else {
                groups[name, default: []].append(0)
            }
        }
        
        var result: [String] = []
        
        for (prefix, numbers) in groups {
            let sortedNumbers = Array(Set(numbers)).sorted()
            var ranges: [(Int, Int)] = []
            var currentRange: (Int, Int)?
            
            for number in sortedNumbers {
                if let current = currentRange, number == current.1 + 1 {
                    currentRange = (current.0, number)
                } else {
                    if let current = currentRange {
                        ranges.append(current)
                    }
                    currentRange = (number, number)
                }
            }
            
            if let current = currentRange {
                ranges.append(current)
            }
            
            let rangeStrings = ranges.map { range in
                if range.0 == range.1 {
                    return "\(prefix)\(range.0)"
                } else {
                    return "\(prefix)\(range.0)–\(range.1)"
                }
            }
            
            result.append(contentsOf: rangeStrings)
        }
        
        return result.joined(separator: ", ")
    }
}
