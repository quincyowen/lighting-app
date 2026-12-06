import Foundation

public enum UniqueOrdered {
    public static func unique<T: Hashable>(_ items: [T]) -> [T] {
        var seen = Set<T>()
        var result: [T] = []
        
        for item in items {
            if !seen.contains(item) {
                seen.insert(item)
                result.append(item)
            }
        }
        
        return result
    }
    
    public static func duplicates<T: Hashable>(_ items: [T]) -> [T] {
        var seen = Set<T>()
        var duplicates = Set<T>()
        var result: [T] = []
        
        for item in items {
            if seen.contains(item) {
                duplicates.insert(item)
            } else {
                seen.insert(item)
            }
        }
        
        // Preserve order of first occurrence
        for item in items {
            if duplicates.contains(item) && !result.contains(item) {
                result.append(item)
            }
        }
        
        return result
    }
}