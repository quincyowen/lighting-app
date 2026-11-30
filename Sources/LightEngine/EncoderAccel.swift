import Foundation

public enum EncoderAccel {
    public static func multiplier(ticksPerSecond: Double) -> Int {
        if ticksPerSecond < 5 {
            return 1
        } else if ticksPerSecond < 15 {
            return 2
        } else if ticksPerSecond < 30 {
            return 4
        } else {
            return 8
        }
    }
}

public struct EncoderSpeed {
    private var recentTicks: [Double] = []
    
    public init() {}
    
    /// Records a tick and returns the step multiplier for it.
    public mutating func tick(at time: Double) -> Int {
        // Add the new tick time
        recentTicks.append(time)
        
        // Remove ticks that are older than 0.5 seconds
        recentTicks = recentTicks.filter { $0 > time - 0.5 }
        
        // Calculate rate (ticks per second)
        let rate = Double(recentTicks.count) / 0.5
        
        // Return the multiplier based on the rate
        return EncoderAccel.multiplier(ticksPerSecond: rate)
    }
}