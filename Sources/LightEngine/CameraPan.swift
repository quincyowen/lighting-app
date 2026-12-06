import Foundation

public enum CameraPan {
    public static func pan(target: [Double], azimuthDegrees: Double, elevationDegrees: Double, dx: Double, dy: Double, unitsPerPoint: Double) -> [Double] {
        guard target.count == 3 else { return target }
        
        let el = max(-89, min(89, elevationDegrees))
        let azRad = azimuthDegrees * .pi / 180
        let elRad = el * .pi / 180
        
        let f = [-cos(elRad) * sin(azRad), -sin(elRad), -cos(elRad) * cos(azRad)]
        let r = [cos(azRad), 0, -sin(azRad)]
        let u = [r[1] * f[2] - r[2] * f[1], r[2] * f[0] - r[0] * f[2], r[0] * f[1] - r[1] * f[0]]
        
        let k = unitsPerPoint
        return [
            target[0] - r[0] * (dx * k) + u[0] * (dy * k),
            target[1] - r[1] * (dx * k) + u[1] * (dy * k),
            target[2] - r[2] * (dx * k) + u[2] * (dy * k)
        ]
    }
}