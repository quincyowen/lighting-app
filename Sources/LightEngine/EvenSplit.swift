import Foundation

public enum EvenSplit {
    public static func sizes(total: Int, parts: Int) -> [Int] {
        let t = max(0, total)
        if parts <= 0 {
            return []
        }
        let base = t / parts
        let extra = t % parts
        var result = [Int](repeating: base, count: parts)
        for i in 0..<extra {
            result[i] += 1
        }
        return result
    }

    public static func split(_ items: [String], parts: Int) -> [[String]] {
        let sizes = sizes(total: items.count, parts: parts)
        var result: [[String]] = []
        var index = 0
        for size in sizes {
            result.append(Array(items[index..<(index + size)]))
            index += size
        }
        return result
    }
}
