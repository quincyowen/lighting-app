import Foundation

public struct BackupMonitor {
    /// state is "waiting", "following" or "takeover".
    public private(set) var state: String
    public private(set) var lastSequence: Int?
    private var lastHeartbeatTime: Double?
    private let interval: Double
    private let misses: Int
    
    public init(interval: Double, misses: Int) {
        self.state = "waiting"
        self.lastSequence = nil
        self.lastHeartbeatTime = nil
        self.interval = interval
        self.misses = misses
    }
    
    public mutating func heartbeat(at time: Double, sequence: Int) {
        guard state != "takeover" else { return }
        guard lastSequence == nil || sequence > lastSequence! else { return }
        
        lastSequence = sequence
        lastHeartbeatTime = time
        state = "following"
    }
    
    /// true only on the call that switches to "takeover".
    public mutating func tick(at time: Double) -> Bool {
        guard state == "following" else { return false }
        guard let lastTime = lastHeartbeatTime else { return false }
        
        // Calculate timeout threshold
        let threshold = lastTime + interval * Double(max(1, misses))
        
        if time > threshold {
            state = "takeover"
            return true
        }
        
        return false
    }
    
    public mutating func reset() {
        state = "waiting"
        lastSequence = nil
        lastHeartbeatTime = nil
    }
}