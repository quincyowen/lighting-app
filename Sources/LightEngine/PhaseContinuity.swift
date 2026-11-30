import Foundation

public enum PhaseContinuity {
    public static func phase(time: Double, hz: Double, offset: Double) -> Double {
        return frac(time * hz + offset)
    }
    
    /// New offset so phase(time:hz: newHz, offset:) equals the old phase at `time`.
    public static func retime(time: Double, oldHz: Double, oldOffset: Double, newHz: Double) -> Double {
        let oldPhase = phase(time: time, hz: oldHz, offset: oldOffset)
        return frac(oldPhase - time * newHz)
    }
    
    private static func frac(_ x: Double) -> Double {
        return x - floor(x)
    }
}