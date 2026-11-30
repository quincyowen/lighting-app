import Foundation

public struct PeakMeter {
    public var holdSeconds: Double
    public var fallPerSecond: Double
    public private(set) var peak: Double
    public init(holdSeconds: Double = 1, fallPerSecond: Double = 0.5)
    {
        self.holdSeconds = holdSeconds
        self.fallPerSecond = fallPerSecond
        self.peak = 0
        self.holdLeft = 0
    }
    
    private var holdLeft: Double
    
    /// Feed a level after dt seconds; returns the new peak.
    public mutating func update(level: Double, dt: Double) -> Double
    {
        let l = max(0, min(1, level))
        let t = max(0, dt)
        
        if l >= peak {
            peak = l
            holdLeft = holdSeconds
            return peak
        }
        else if holdLeft >= t {
            holdLeft -= t
            return peak
        }
        else {
            let fall = t - holdLeft
            holdLeft = 0
            peak = max(l, peak - fallPerSecond * fall)
            return peak
        }
    }
}