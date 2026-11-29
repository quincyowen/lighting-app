import Foundation

public enum UniverseTabs {
    public struct Entry: Equatable {
        public let id: String
        public let universe: Int
        public let address: Int
        public init(id: String, universe: Int, address: Int) {
            self.id = id
            self.universe = universe
            self.address = address
        }
    }
    public struct Tab: Equatable {
        public let universe: Int
        public let ids: [String]
        public let channelsUsed: Int
        public init(universe: Int, ids: [String], channelsUsed: Int) {
            self.universe = universe
            self.ids = ids
            self.channelsUsed = channelsUsed
        }
    }
    /// footprint maps a fixture id to its channel count.
    public static func tabs(_ entries: [Entry], footprint: [String: Int]) -> [Tab] {
        // Group entries by universe
        var universeMap: [Int: [Entry]] = [:]
        for entry in entries {
            universeMap[entry.universe, default: []].append(entry)
        }
        
        // Sort universes ascending
        let sortedUniverses = universeMap.keys.sorted()
        
        // Create tabs for each universe
        var result: [Tab] = []
        for universe in sortedUniverses {
            let entriesForUniverse = universeMap[universe]!
            
            // Sort entries by address ascending, then by id ascending
            let sortedEntries = entriesForUniverse.sorted { entry1, entry2 in
                if entry1.address == entry2.address {
                    return entry1.id < entry2.id
                }
                return entry1.address < entry2.address
            }
            
            // Calculate channels used
            let channelsUsed = sortedEntries.reduce(0) { sum, entry in
                sum + (footprint[entry.id] ?? 0)
            }
            
            // Create tab with sorted ids
            let ids = sortedEntries.map { $0.id }
            
            result.append(Tab(universe: universe, ids: ids, channelsUsed: channelsUsed))
        }
        
        return result
    }
}