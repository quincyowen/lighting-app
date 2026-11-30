import Foundation

public enum TempoRamp {
    public static func bpm(at t: Double, from a: Double, to b: Double, duration: Double) -> Double {
        if duration <= 0 {
            return t < 0 ? a : b
        }
        
        if t < 0 {
            return a
        } else if t >= duration {
            return b
        } else {
            return a + (b - a) * t / duration
        }
    }
    
    public static func beats(at t: Double, from a: Double, to b: Double, duration: Double) -> Double {
        if duration <= 0 {
            return t < 0 ? a * t / 60 : b * t / 60
        }
        
        if t < 0 {
            return a * t / 60
        } else if t <= duration {
            let beats = (a * t + (b - a) * t * t / (2 * duration)) / 60
            return beats
        } else {
            // Calculate beats at the end of the ramp
            let rampBeats = (a * duration + (b - a) * duration * duration / (2 * duration)) / 60
            // Add the beats after the ramp
            let postRampBeats = b * (t - duration) / 60
            return rampBeats + postRampBeats
        }
    }
}