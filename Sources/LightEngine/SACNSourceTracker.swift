import Foundation

public struct SACNSourceTracker {
    public static let timeout: Double = 2.5
    private var sources: [String: [Int: (time: Double, priority: Int)]] = [:]
    
    public init() {}
    
    public mutating func receive(source: String, universe: Int, priority: Int, terminated: Bool, time: Double) {
        let key = "\(source):\(universe)"
        if terminated {
            sources[source]?.removeValue(forKey: universe)
        } else {
            let clampedPriority = max(0, min(200, priority))
            if sources[source] == nil {
                sources[source] = [:]
            }
            sources[source]?[universe] = (time, clampedPriority)
        }
    }
    
    /// Live sources on the universe, sorted by name.
    public func activeSources(universe: Int, time: Double) -> [String] {
        var activeSources: [String] = []
        
        for (source, universes) in sources {
            if let entry = universes[universe] {
                if time - entry.time <= SACNSourceTracker.timeout {
                    activeSources.append(source)
                }
            }
        }
        
        return activeSources.sorted()
    }
    
    /// Live sources that share the highest priority on the universe, sorted by name.
    public func winners(universe: Int, time: Double) -> [String] {
        var activeEntries: [(source: String, priority: Int)] = []
        
        for (source, universes) in sources {
            if let entry = universes[universe] {
                if time - entry.time <= SACNSourceTracker.timeout {
                    activeEntries.append((source, entry.priority))
                }
            }
        }
        
        guard !activeEntries.isEmpty else {
            return []
        }
        
        let maxPriority = activeEntries.map { $0.priority }.max()!
        return activeEntries
            .filter { $0.priority == maxPriority }
            .map { $0.source }
            .sorted()
    }
}