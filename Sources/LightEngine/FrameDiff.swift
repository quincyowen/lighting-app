import Foundation

public enum FrameDiff {
    public static func changed(old: [UInt8], new: [UInt8]) -> [Int] {
        let maxCount = max(old.count, new.count)
        var result: [Int] = []
        
        for i in 0..<maxCount {
            let oldVal = i < old.count ? old[i] : 0
            let newVal = i < new.count ? new[i] : 0
            
            if oldVal != newVal {
                result.append(i)
            }
        }
        
        return result
    }
    
    public static func ranges(_ indices: [Int]) -> [[Int]] {
        guard !indices.isEmpty else { return [] }
        
        let sorted = indices.sorted()
        var result: [[Int]] = []
        var start = sorted[0]
        var count = 1
        
        for i in 1..<sorted.count {
            if sorted[i] == sorted[i-1] + 1 {
                count += 1
            } else {
                result.append([start, count])
                start = sorted[i]
                count = 1
            }
        }
        
        result.append([start, count])
        return result
    }
}