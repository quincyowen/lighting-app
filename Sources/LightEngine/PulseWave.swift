import Foundation

public enum PulseWave {
    /// Intensity 0...1 at a phase of one pulse.
    public static func level(phase: Double, rise: Double, hold: Double, fall: Double) -> Double {
        let r = max(0, rise)
        let h = max(0, hold)
        let f = max(0, fall)
        
        let total = r + h + f
        let scaledR = total > 1 ? r / total : r
        let scaledH = total > 1 ? h / total : h
        let scaledF = total > 1 ? f / total : f
        
        let p = phase - floor(phase)
        
        if p < scaledR {
            return p / scaledR
        } else if p < scaledR + scaledH {
            return 1
        } else if p < scaledR + scaledH + scaledF {
            return 1 - (p - scaledR - scaledH) / scaledF
        } else {
            return 0
        }
    }
    
    /// Phase 0..<1 after `time` seconds at `rate` pulses per second.
    public static func phase(time: Double, rate: Double) -> Double {
        if rate <= 0 {
            return 0
        }
        let x = time * rate
        return x - floor(x)
    }
}