import Foundation

public struct FogTimer: Equatable {
    public var interval: Double
    public var duration: Double
    public var level: Double
    
    public init(interval: Double, duration: Double, level: Double) {
        self.interval = interval
        self.duration = duration
        self.level = level
    }
    
    /// Output 0...1 at this many seconds since the timer started.
    public func output(elapsed: Double) -> Double {
        if interval <= 0 || duration <= 0 || elapsed < 0 {
            return 0
        }
        
        let phase = elapsed.truncatingRemainder(dividingBy: interval)
        let d = min(duration, interval)
        
        if phase < d {
            return max(0, min(1, level))
        } else {
            return 0
        }
    }
    
    /// Start time of the next burst strictly after elapsed.
    public func nextBurst(after elapsed: Double) -> Double {
        if interval <= 0 {
            return .infinity
        }
        
        if elapsed < 0 {
            return 0
        }
        
        let next = (elapsed / interval).rounded(.down) + 1
        return next * interval
    }
}