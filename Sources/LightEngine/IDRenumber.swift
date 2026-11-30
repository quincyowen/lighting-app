import Foundation

public enum IDRenumber {
    /// Old ID → new ID for the selected fixtures, in selection order.
    public static func renumber(_ ids: [Int], start: Int, step: Int, taken: Set<Int>) -> [Int: Int] {
        let s = max(1, step)
        var blocked = taken.subtracting(Set(ids))
        var candidate = start
        var result: [Int: Int] = [:]
        
        for id in ids {
            if result[id] != nil {
                // Skip already mapped IDs (duplicates)
                continue
            }
            
            while blocked.contains(candidate) || result.values.contains(candidate) {
                candidate += s
            }
            
            result[id] = candidate
            candidate += s
        }
        
        return result
    }
}