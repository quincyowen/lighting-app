import Foundation

public enum ChunkRanges {
    public static func ranges(count: Int, size: Int) -> [Range<Int>] {
        guard count > 0, size > 0 else {
            return []
        }
        
        var result: [Range<Int>] = []
        var start = 0
        
        while start < count {
            let end = min(start + size, count)
            result.append(start..<end)
            start += size
        }
        
        return result
    }
}
