import Foundation

public enum CueSearch {
    public static func matches(_ query: String, ids: [String], numbers: [String], names: [String]) -> [String] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        if q.isEmpty {
            return []
        }
        
        let n = min(ids.count, numbers.count, names.count)
        var result: [String] = []
        
        // First, find cues by exact number match
        for i in 0..<n {
            if numbers[i] == q {
                result.append(ids[i])
            }
        }
        
        // Then, find cues by name containing the query (excluding already found ones)
        for i in 0..<n {
            if names[i].lowercased().contains(q) && !result.contains(ids[i]) {
                result.append(ids[i])
            }
        }
        
        return result
    }
}