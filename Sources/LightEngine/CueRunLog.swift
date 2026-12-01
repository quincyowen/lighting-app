import Foundation

public struct CueRun: Equatable {
    public var cue: String
    public var start: Double
    public var duration: Double?
    
    public init(cue: String, start: Double, duration: Double?) {
        self.cue = cue
        self.start = start
        self.duration = duration
    }
}

public enum CueRunLog {
    /// events: (cue label, time in seconds) in any order. stop: when the show ended, or nil if still running.
    public static func runs(_ events: [(String, Double)], stop: Double?) -> [CueRun] {
        // Sort events by time ascending while maintaining original order for equal times
        let sortedEvents = events.enumerated().sorted { event1, event2 in
            if event1.element.1 == event2.element.1 {
                return event1.offset < event2.offset
            }
            return event1.element.1 < event2.element.1
        }
        
        // Create CueRun objects with durations
        var runs: [CueRun] = []
        for (index, event) in sortedEvents.enumerated() {
            let cue = event.element.0
            let start = event.element.1
            
            var duration: Double?
            if index < sortedEvents.count - 1 {
                // Not the last event, duration is next start time minus current start time
                let nextStart = sortedEvents[index + 1].element.1
                duration = nextStart - start
            } else {
                // Last event
                if let stop = stop, stop >= start {
                    duration = stop - start
                } else {
                    duration = nil
                }
            }
            
            runs.append(CueRun(cue: cue, start: start, duration: duration))
        }
        
        return runs
    }
    
    public static func total(_ runs: [CueRun]) -> Double {
        return runs.compactMap { $0.duration }.reduce(0, +)
    }
    
    public static func text(seconds: Double) -> String {
        let s = Int(seconds.rounded())
        if s < 0 {
            return "0:00"
        }
        
        if s >= 3600 {
            let hours = s / 3600
            let minutes = (s % 3600) / 60
            let seconds = s % 60
            return "\(hours):\(String(format: "%02d", minutes)):\(String(format: "%02d", seconds))"
        } else {
            let minutes = s / 60
            let seconds = s % 60
            return "\(minutes):\(String(format: "%02d", seconds))"
        }
    }
}