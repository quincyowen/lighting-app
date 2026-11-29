import Foundation

public enum PoolSlots {
    public static func nextFree(_ used: Set<Int>, start: Int = 1) -> Int {
        let actualStart = max(1, start)
        var candidate = actualStart
        while used.contains(candidate) {
            candidate += 1
        }
        return candidate
    }
    
    public static func freeRun(_ used: Set<Int>, count: Int, start: Int = 1) -> [Int] {
        if count <= 0 {
            return []
        }
        
        let actualStart = max(1, start)
        var result: [Int] = []
        var candidate = actualStart
        
        while result.count < count {
            if !used.contains(candidate) {
                result.append(candidate)
            }
            candidate += 1
        }
        
        return result
    }
    
    /// First s >= start where s..<(s + count) are all free.
    public static func block(_ used: Set<Int>, count: Int, start: Int = 1) -> Int {
        if count <= 0 {
            return max(1, start)
        }
        
        let actualStart = max(1, start)
        var candidate = actualStart
        
        while true {
            var allFree = true
            for i in 0..<count {
                if used.contains(candidate + i) {
                    allFree = false
                    break
                }
            }
            
            if allFree {
                return candidate
            }
            
            candidate += 1
        }
    }
    
    /// Old number → new number, renumbering to 1...n in ascending order of the old numbers.
    public static func compacted(_ used: Set<Int>) -> [Int: Int] {
        let sortedUsed = used.sorted()
        var result: [Int: Int] = [:]
        
        for (index, value) in sortedUsed.enumerated() {
            result[value] = index + 1
        }
        
        return result
    }
}