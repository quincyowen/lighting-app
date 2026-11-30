import Foundation

public enum ProfileChannelOps {
    public static func inserting(_ channels: [String], name: String, at index: Int) -> [String] {
        var result = channels
        let insertIndex = max(0, min(index, channels.count))
        result.insert(name, at: insertIndex)
        return result
    }
    
    public static func removing(_ channels: [String], at index: Int) -> [String] {
        var result = channels
        if index >= 0 && index < channels.count {
            result.remove(at: index)
        }
        return result
    }
    
    public static func moving(_ channels: [String], from: Int, to: Int) -> [String] {
        var result = channels
        if from < 0 || from >= channels.count {
            return result
        }
        
        let item = result.remove(at: from)
        let insertIndex = max(0, min(to, result.count))
        result.insert(item, at: insertIndex)
        return result
    }
    
    /// Old offset → new offset for channels that still exist.
    public static func offsetMap(old: [String], new: [String]) -> [Int: Int] {
        var map: [Int: Int] = [:]
        var newIndices: [String: [Int]] = [:]
        
        // Build a mapping of each name to its indices in the new array
        for (index, name) in new.enumerated() {
            if newIndices[name] == nil {
                newIndices[name] = []
            }
            newIndices[name]?.append(index)
        }
        
        // For each item in old array, find its corresponding index in new array
        for (oldIndex, name) in old.enumerated() {
            if let newIndicesForName = newIndices[name], !newIndicesForName.isEmpty {
                // Take the first available index from new array for this name
                var indicesCopy = newIndicesForName
                let newIndex = indicesCopy.removeFirst()
                map[oldIndex] = newIndex
                newIndices[name] = indicesCopy
            }
        }
        
        return map
    }
}