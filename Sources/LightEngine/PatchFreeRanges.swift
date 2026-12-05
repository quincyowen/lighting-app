import Foundation

public enum PatchFreeRanges {
    /// Free 1-based address ranges in a universe of `size` channels, in ascending order.
    public static func free(used: [(start: Int, count: Int)], size: Int = 512) -> [ClosedRange<Int>] {
        if size <= 0 {
            return []
        }
        
        var taken = Array(repeating: false, count: size + 1)
        
        for span in used {
            let lo = max(span.start, 1)
            let hi = min(span.start + span.count - 1, size)
            if lo <= hi {
                for i in lo...hi {
                    taken[i] = true
                }
            }
        }
        
        var freeRanges: [ClosedRange<Int>] = []
        var currentStart: Int? = nil
        
        for i in 1...size {
            if !taken[i] {
                if currentStart == nil {
                    currentStart = i
                }
            } else {
                if let start = currentStart {
                    freeRanges.append(start...i - 1)
                    currentStart = nil
                }
            }
        }
        
        if let start = currentStart {
            freeRanges.append(start...size)
        }
        
        return freeRanges
    }
    
    /// The first start address of a free range with at least `count` channels, or nil.
    public static func firstFit(count: Int, used: [(start: Int, count: Int)], size: Int = 512) -> Int? {
        if count <= 0 {
            return nil
        }
        
        for range in free(used: used, size: size) {
            if range.count >= count {
                return range.lowerBound
            }
        }
        
        return nil
    }
}
