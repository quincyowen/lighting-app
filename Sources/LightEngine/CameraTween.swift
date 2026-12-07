import Foundation

public enum CameraTween {
    public static func step(from: OrbitState, to: OrbitState, t: Double) -> OrbitState {
        // Handle NaN case
        let tClamped = t.isNaN ? 0 : min(max(t, 0), 1)
        
        // Eased interpolation
        let e = tClamped * tClamped * (3 - 2 * tClamped)
        
        // Handle azimuth wrapping
        var d = (to.azimuth - from.azimuth).truncatingRemainder(dividingBy: 360)
        if d > 180 {
            d -= 360
        }
        if d < -180 {
            d += 360
        }
        
        let a = from.azimuth + d * e
        
        // Wrap azimuth to [0, 360)
        let azimuth = a.truncatingRemainder(dividingBy: 360)
        let azimuthWrapped = azimuth < 0 ? azimuth + 360 : azimuth
        
        let elevation = from.elevation + (to.elevation - from.elevation) * e
        let radius = from.radius + (to.radius - from.radius) * e
        
        return OrbitState(azimuth: azimuthWrapped, elevation: elevation, radius: radius)
    }
}