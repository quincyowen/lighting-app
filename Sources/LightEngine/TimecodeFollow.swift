import Foundation

public struct TimecodeFollow {
    private var freewheel: Double
    private var lastTimecode: Double?
    private var lastLocal: Double?
    
    public init(freewheel: Double) {
        self.freewheel = max(0, freewheel)
    }
    
    public mutating func receive(timecode: Double, at local: Double) {
        self.lastTimecode = timecode
        self.lastLocal = local
    }
    
    /// Current timecode position, or nil when nothing was received or the signal is gone.
    public func position(at local: Double) -> Double? {
        guard let lastTimecode = self.lastTimecode, let lastLocal = self.lastLocal else {
            return nil
        }
        
        let gap = local - lastLocal
        
        if gap < 0 {
            return lastTimecode
        } else if gap <= freewheel {
            return lastTimecode + gap
        } else {
            return nil
        }
    }
    
    public func isRunning(at local: Double) -> Bool {
        return position(at: local) != nil
    }
}