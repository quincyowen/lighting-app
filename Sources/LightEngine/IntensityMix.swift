import Foundation

public enum PlaybackPriority: Int, Comparable {
    case lowest = 0, low, ltp, high, highest, htp, swap, superPriority
    public static func < (a: PlaybackPriority, b: PlaybackPriority) -> Bool { a.rawValue < b.rawValue }
}

public struct IntensityEntry: Equatable {
    public var id: String
    public var priority: PlaybackPriority
    public var level: Double
    public var serial: Int   // higher = activated more recently
    public init(id: String, priority: PlaybackPriority, level: Double, serial: Int) { self.id = id; self.priority = priority; self.level = level; self.serial = serial }
}

public enum IntensityMix {
    public static func resolve(_ entries: [IntensityEntry]) -> Double {
        guard !entries.isEmpty else { return 0 }
        
        let top = entries.map { $0.priority }.max()!
        let group = entries.filter { $0.priority == top }
        
        let value: Double
        if top == .htp {
            let maxLevel = group.map { $0.level }.max()!
            value = maxLevel
        } else {
            let winner = group.max { $0.serial < $1.serial }!
            value = winner.level
        }
        
        return min(1, max(0, value))
    }
    
    public static func winners(_ entries: [IntensityEntry]) -> [String] {
        guard !entries.isEmpty else { return [] }
        
        let top = entries.map { $0.priority }.max()!
        let group = entries.filter { $0.priority == top }
        
        if top == .htp {
            let maxLevel = group.map { $0.level }.max()!
            return group.filter { $0.level == maxLevel }.map { $0.id }.sorted()
        } else {
            let winner = group.max { $0.serial < $1.serial }!
            return [winner.id]
        }
    }
}