import Foundation

public enum FrameTimeline {
    /// times: frame timestamps in seconds, ascending.
    public static func index(times: [Double], at time: Double, loop: Bool) -> Int?
    {
        guard !times.isEmpty else {
            return nil
        }
        
        let duration = times.last!
        var t = time
        
        if loop && duration > 0 {
            t = time - duration * floor(time / duration)
        }
        
        // Find the last frame with times[i] <= t + 1e-9
        for i in stride(from: times.count - 1, through: 0, by: -1) {
            if times[i] <= t + 1e-9 {
                return i
            }
        }
        
        return nil
    }
    
    /// Times inside from...to, shifted so `from` becomes 0.
    public static func trimmed(times: [Double], from: Double, to: Double) -> [Double]
    {
        guard from <= to else {
            return []
        }
        
        return times.filter { from <= $0 && $0 <= to }.map { $0 - from }
    }
}