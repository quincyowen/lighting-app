import Foundation

public struct TimelineEvent: Equatable {
    public var time: Double
    public var cueID: String
    public var on: Bool
    public init(time: Double, cueID: String, on: Bool) { self.time = time; self.cueID = cueID; self.on = on }
}

public enum TimelineEvents {
    public static func due(_ events: [TimelineEvent], previous: Double, now: Double) -> [TimelineEvent] {
        if now <= previous { return [] }
        
        let orderedEvents = events.enumerated().sorted { ($0.element.time, $0.offset) < ($1.element.time, $1.offset) }.map { $0.element }
        return orderedEvents.filter { previous < $0.time && $0.time <= now }
    }
    
    public static func state(_ events: [TimelineEvent], at time: Double) -> [String: Bool] {
        var result: [String: Bool] = [:]
        
        let orderedEvents = events.enumerated().sorted { ($0.element.time, $0.offset) < ($1.element.time, $1.offset) }.map { $0.element }
        
        for e in orderedEvents where e.time <= time {
            result[e.cueID] = e.on
        }
        
        return result
    }
}