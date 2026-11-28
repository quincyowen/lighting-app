import Foundation

public enum NumberRanges {
    public static func format(_ numbers: [Int]) -> String {
        guard !numbers.isEmpty else {
            return ""
        }
        
        let sortedUniqueNumbers = Array(Set(numbers)).sorted()
        
        var ranges: [[Int]] = []
        var currentRange: [Int] = [sortedUniqueNumbers[0]]
        
        for i in 1..<sortedUniqueNumbers.count {
            if sortedUniqueNumbers[i] == currentRange.last! + 1 {
                currentRange.append(sortedUniqueNumbers[i])
            } else {
                ranges.append(currentRange)
                currentRange = [sortedUniqueNumbers[i]]
            }
        }
        ranges.append(currentRange)
        
        return ranges.map { range in
            if range.count == 1 {
                return "\(range[0])"
            } else {
                return "\(range[0])-\(range.last!)"
            }
        }.joined(separator: ", ")
    }
    
    public static func parse(_ text: String) -> [Int]? {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else {
            return []
        }
        
        let parts = text.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        
        var result: [Int] = []
        
        for part in parts {
            if part.isEmpty {
                return nil
            }
            
            let subParts = part.components(separatedBy: "-").map { $0.trimmingCharacters(in: .whitespaces) }
            
            switch subParts.count {
            case 1:
                guard let number = Int(subParts[0]) else {
                    return nil
                }
                result.append(number)
            case 2:
                guard let start = Int(subParts[0]),
                      let end = Int(subParts[1]),
                      start <= end else {
                    return nil
                }
                result.append(contentsOf: Array(start...end))
            default:
                return nil
            }
        }
        
        return Array(Set(result)).sorted()
    }
}