import Foundation

public enum SplitFade {
    public struct Timing: Equatable {
        public var inFade: Double
        public var outFade: Double
        public var inDelay: Double
        public var outDelay: Double
        public init(inFade: Double = 0, outFade: Double = 0, inDelay: Double = 0, outDelay: Double = 0) {
            self.inFade = inFade
            self.outFade = outFade
            self.inDelay = inDelay
            self.outDelay = outDelay
        }
    }
    /// Value `elapsed` seconds after Go for a channel moving from `from` to `to`.
    public static func value(from: Double, to: Double, elapsed: Double, timing: Timing) -> Double {
        // Handle case where from == to
        if from == to {
            return to
        }
        
        // Determine fade and delay based on whether we're rising or falling
        let fade = to > from ? timing.inFade : timing.outFade
        let delay = to > from ? timing.inDelay : timing.outDelay
        
        // Calculate local time relative to delay
        let local = elapsed - delay
        
        // If we haven't started the fade yet, return the starting value
        if local < 0 {
            return from
        }
        
        // If fade duration is zero or negative, return the target value
        if fade <= 0 {
            return to
        }
        
        // Calculate progress through the fade
        let progress = min(1, local / fade)
        return from + (to - from) * progress
    }
    
    /// Seconds until the channel reaches `to`.
    public static func duration(from: Double, to: Double, timing: Timing) -> Double {
        // Handle case where from == to
        if from == to {
            return 0
        }
        
        // Determine fade and delay based on whether we're rising or falling
        let fade = to > from ? timing.inFade : timing.outFade
        let delay = to > from ? timing.inDelay : timing.outDelay
        
        // Total duration is delay plus fade time
        return max(0, delay) + max(0, fade)
    }
}