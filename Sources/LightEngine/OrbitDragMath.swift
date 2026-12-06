import Foundation

public struct OrbitState: Equatable {
    public var azimuth: Double
    public var elevation: Double
    public var radius: Double
    public init(azimuth: Double, elevation: Double, radius: Double) {
        self.azimuth = azimuth
        self.elevation = elevation
        self.radius = radius
    }
}

public enum OrbitDragMath {
    public static func drag(_ s: OrbitState, dx: Double, dy: Double, degreesPerPoint: Double) -> OrbitState {
        var azimuth = s.azimuth - dx * degreesPerPoint
        azimuth = azimuth.truncatingRemainder(dividingBy: 360)
        if azimuth < 0 {
            azimuth += 360
        }
        var elevation = s.elevation + dy * degreesPerPoint
        elevation = min(max(elevation, -89), 89)
        return OrbitState(azimuth: azimuth, elevation: elevation, radius: s.radius)
    }

    public static func zoom(_ s: OrbitState, steps: Double, factorPerStep: Double, minRadius: Double, maxRadius: Double) -> OrbitState {
        var radius = s.radius * pow(factorPerStep, steps)
        radius = min(max(radius, minRadius), maxRadius)
        return OrbitState(azimuth: s.azimuth, elevation: s.elevation, radius: radius)
    }
}