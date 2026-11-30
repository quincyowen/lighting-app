import Foundation

public enum ClockOffset {
    /// t1 = request sent (local), t2 = request received (remote), t3 = reply sent (remote), t4 = reply received (local).
    public static func offset(t1: Double, t2: Double, t3: Double, t4: Double) -> Double {
        return ((t2 - t1) + (t3 - t4)) / 2
    }
    
    public static func delay(t1: Double, t2: Double, t3: Double, t4: Double) -> Double {
        return (t4 - t1) - (t3 - t2)
    }
    
    /// samples: each [t1, t2, t3, t4]. Offset of the usable sample with the smallest delay, or nil.
    public static func best(_ samples: [[Double]]) -> Double? {
        var bestOffset: Double?
        var bestDelay: Double = .greatestFiniteMagnitude
        
        for sample in samples {
            // Skip samples that don't have exactly 4 values
            guard sample.count == 4 else {
                continue
            }
            
            let t1 = sample[0]
            let t2 = sample[1]
            let t3 = sample[2]
            let t4 = sample[3]
            
            let delay = ClockOffset.delay(t1: t1, t2: t2, t3: t3, t4: t4)
            
            // Skip samples with negative delay
            guard delay >= 0 else {
                continue
            }
            
            // Check if this is the best (smallest) delay so far
            if delay < bestDelay {
                bestDelay = delay
                bestOffset = ClockOffset.offset(t1: t1, t2: t2, t3: t3, t4: t4)
            }
        }
        
        return bestOffset
    }
}