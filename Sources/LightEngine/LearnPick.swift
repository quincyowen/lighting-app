import Foundation

public struct LearnEvent: Equatable {
    public var source: String
    public var time: Double
    public init(source: String, time: Double) {
        self.source = source
        self.time = time
    }
}

public enum LearnPick {
    public static func pick(_ events: [LearnEvent], ignoring prefixes: [String], window: Double?) -> String?
    {
        // Filter out events whose source has any of the prefixes
        let filteredEvents = events.filter { event in
            !prefixes.contains { prefix in
                event.source.hasPrefix(prefix)
            }
        }
        
        // If no events remain after filtering, return nil
        guard !filteredEvents.isEmpty else {
            return nil
        }
        
        // If window is specified, filter events to only include those within the time window
        let latestTime = filteredEvents.max { $0.time < $1.time }!.time
        let windowedEvents = window != nil ? filteredEvents.filter { $0.time >= latestTime - window! } : filteredEvents
        
        // If no events remain after window filtering, return nil
        guard !windowedEvents.isEmpty else {
            return nil
        }
        
        // Count events per source
        var counts: [String: Int] = [:]
        var firstOccurrences: [String: Double] = [:]
        
        for event in windowedEvents {
            counts[event.source, default: 0] += 1
            
            if firstOccurrences[event.source] == nil {
                firstOccurrences[event.source] = event.time
            }
        }
        
        // Find the maximum count
        let maxCount = counts.values.max()!
        
        // Get all sources with maximum count
        let candidates = counts.compactMap { key, value in
            value == maxCount ? key : nil
        }
        
        // Among candidates, find the one whose first occurrence comes earliest
        let earliestFirstOccurrence = candidates.map { firstOccurrences[$0]! }.min()!
        
        return candidates.first { firstOccurrences[$0] == earliestFirstOccurrence }!
    }
}