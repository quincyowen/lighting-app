import Foundation

public enum UniverseRemap {
    public static func apply(_ universe: Int, map: [Int: Int]) -> Int {
        return map[universe] ?? universe
    }
    
    /// Target universes that two or more different source universes land on.
    public static func collisions(sources: [Int], map: [Int: Int]) -> [Int] {
        let uniqueSources = Set(sources)
        var targetCounts: [Int: Int] = [:]
        
        for source in uniqueSources {
            let target = apply(source, map: map)
            targetCounts[target, default: 0] += 1
        }
        
        return targetCounts.compactMap { target, count in
            count >= 2 ? target : nil
        }.sorted()
    }
    
    /// Map keys whose target is outside 1...63999.
    public static func invalid(_ map: [Int: Int]) -> [Int] {
        return map.compactMap { key, value in
            value < 1 || value > 63999 ? key : nil
        }.sorted()
    }
}