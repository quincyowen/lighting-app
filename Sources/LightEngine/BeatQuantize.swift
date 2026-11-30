import Foundation

public enum BeatQuantize {
    /// Time of the next grid point at or after now.
    public static func nextFire(now: Double, origin: Double, bpm: Double, beats: Double) -> Double {
        if bpm <= 0 || beats <= 0 {
            return now
        }
        
        let period = 60 / bpm * beats
        let k = ceil((now - origin) / period - 1e-9)
        return origin + k * period
    }
    
    /// Position inside the current grid step, 0..<1.
    public static func phase(now: Double, origin: Double, bpm: Double, beats: Double) -> Double {
        if bpm <= 0 || beats <= 0 {
            return 0
        }
        
        let period = 60 / bpm * beats
        let x = (now - origin) / period
        return x - floor(x)
    }
}