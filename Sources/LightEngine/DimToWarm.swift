import Foundation

public enum DimToWarm {
    public static func kelvin(level: Double, warm: Double, full: Double, curve: Double) -> Double {
        let clampedLevel = max(0, min(1, level))
        let effectiveCurve = curve <= 0 ? 1.0 : curve
        return warm + (full - warm) * pow(clampedLevel, effectiveCurve)
    }
    
    /// One update step of the filament lag. upTime/downTime are time constants in seconds.
    public static func lag(current: Double, target: Double, dt: Double, upTime: Double, downTime: Double) -> Double {
        if dt <= 0 {
            return current
        }
        
        let tau = target > current ? upTime : downTime
        
        if tau <= 0 {
            return target
        }
        
        let a = 1 - exp(-dt / tau)
        return current + (target - current) * a
    }
}