import Foundation

public struct OrbitPoint: Equatable {
    public var x: Double
    public var y: Double
    public var z: Double
    public init(x: Double, y: Double, z: Double) {
        self.x = x
        self.y = y
        self.z = z
    }
}

public enum OrbitCamera {
    public static func position(azimuthDegrees: Double, elevationDegrees: Double, radius: Double) -> OrbitPoint {
        let clampedElevationDegrees = clampedElevation(elevationDegrees)
        let el = clampedElevationDegrees * .pi / 180
        let az = azimuthDegrees * .pi / 180
        let r = max(radius, 0.1)
        
        let x = r * cos(el) * sin(az)
        let y = r * sin(el)
        let z = r * cos(el) * cos(az)
        
        return OrbitPoint(x: x, y: y, z: z)
    }
    
    public static func clampedElevation(_ degrees: Double) -> Double {
        return min(max(degrees, -89), 89)
    }
}
