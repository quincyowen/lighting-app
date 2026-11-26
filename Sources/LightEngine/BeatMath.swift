import Foundation

public enum BeatMath {
    /// Lightkey beat multiplier range is ÷12 … ×12.
    public static func clampMultiplier(_ m: Double) -> Double {
        return min(12, max(1.0 / 12.0, m))
    }
    
    /// Seconds per (multiplied) beat. ×2 = twice as fast.
    public static func beatSeconds(bpm: Double, multiplier: Double) -> Double {
        let clampedMultiplier = clampMultiplier(multiplier)
        return 60 / max(bpm, 1) / clampedMultiplier
    }
    
    /// Length of a step measured in beats.
    public static func stepSeconds(lengthBeats: Double, bpm: Double, multiplier: Double) -> Double {
        let beatSec = beatSeconds(bpm: bpm, multiplier: multiplier)
        return max(0, lengthBeats) * beatSec
    }
    
    /// Quantized start: the first grid time >= now. Grid = origin + offsetBeats * beat + k * beat * quantum, k any integer.
    public static func nextQuantizedStart(now: Double, origin: Double, bpm: Double, multiplier: Double, quantum: Int, offsetBeats: Double) -> Double {
        let beat = beatSeconds(bpm: bpm, multiplier: multiplier)
        let g = beat * Double(max(1, quantum))
        let base = origin + offsetBeats * beat
        let k = ceil((now - base) / g - 1e-9)
        return base + k * g
    }
}