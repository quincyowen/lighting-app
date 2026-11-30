import Foundation

public struct OutputWatchdog {
    private var timeout: Double
    private var lastFrameTime: Double?
    
    public init(timeout: Double) {
        self.timeout = max(0, timeout)
        self.lastFrameTime = nil
    }
    
    public mutating func frame(at time: Double) {
        if let currentLast = lastFrameTime {
            lastFrameTime = max(currentLast, time)
        } else {
            lastFrameTime = time
        }
    }
    
    /// "waiting", "live" or "stale".
    public func state(at time: Double) -> String {
        guard let last = lastFrameTime else {
            return "waiting"
        }
        
        if time - last <= timeout {
            return "live"
        } else {
            return "stale"
        }
    }
    
    /// "output", "hold" or "blackout".
    public func action(at time: Double, hold: Double) -> String {
        let state = self.state(at: time)
        
        switch state {
        case "waiting":
            return "blackout"
        case "live":
            return "output"
        case "stale":
            let holdDuration = max(0, hold)
            if time - (lastFrameTime ?? 0) <= timeout + holdDuration {
                return "hold"
            } else {
                return "blackout"
            }
        default:
            return "blackout"
        }
    }
}