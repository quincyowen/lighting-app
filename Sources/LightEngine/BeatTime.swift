import Foundation

public enum BeatTime {
    /// Seconds that `beats` last at `bpm`. 0 when bpm <= 0.
    public static func seconds(bpm: Double, beats: Double) -> Double {
        if bpm <= 0 {
            return 0
        }
        return beats * 60 / bpm
    }
    
    /// Beats that fit in `seconds` at `bpm`. 0 when bpm <= 0.
    public static func beats(bpm: Double, seconds: Double) -> Double {
        if bpm <= 0 {
            return 0
        }
        return seconds * bpm / 60
    }
    
    /// `seconds` rounded to the nearest half beat (never below half a beat), returned in seconds. Returns `seconds` unchanged when bpm <= 0.
    public static func snappedFade(bpm: Double, seconds: Double) -> Double {
        if bpm <= 0 {
            return seconds
        }
        let b = beats(bpm: bpm, seconds: seconds)
        let halves = (b * 2).rounded()
        let snapped = max(halves, 1) / 2
        return seconds(bpm: bpm, beats: snapped)
    }
}
