import Foundation

public struct FrameRatePacer {
    public init(fps: Double) {
        self.fps = fps
        self.interval = fps > 0 ? 1 / fps : 0
        self.due = nil
        self.lastAccepted = nil
    }
    
    private let fps: Double
    private let interval: Double
    private var due: Double?
    private var lastAccepted: Double?
    
    /// True when a frame arriving at `time` (seconds) should be processed.
    public mutating func accept(time: Double) -> Bool {
        if due == nil || time < (lastAccepted ?? 0) {
            // No state yet, or clock went backwards
            due = time + interval
            lastAccepted = time
            return true
        } else if time + 0.0005 >= due! {
            // Accept the frame
            due! += interval
            if due! <= time {
                // Fell far behind, reset due time
                due = time + interval
            }
            lastAccepted = time
            return true
        } else {
            // Reject the frame
            return false
        }
    }
}