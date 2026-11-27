import Foundation

public enum TimelineAdvance: Equatable {
    case fire([TimelineEvent])
    case chase([String: Bool])
}

public struct TimelinePlayer: Equatable {
    public var events: [TimelineEvent]
    public var lastTime: Double?
    public var maxJump: Double
    public init(events: [TimelineEvent], maxJump: Double = 2) { self.events = events; self.lastTime = nil; self.maxJump = maxJump }
    public mutating func advance(to time: Double) -> TimelineAdvance {
        guard let prev = lastTime else { 
            lastTime = time
            return .chase(TimelineEvents.state(events, at: time))
        }
        
        if time < prev || time - prev > maxJump {
            lastTime = time
            return .chase(TimelineEvents.state(events, at: time))
        }
        
        lastTime = time
        return .fire(TimelineEvents.due(events, previous: prev, now: time))
    }
}