import Foundation

public enum JoystickMove {
    public static func deadZone(_ value: Double, threshold: Double) -> Double {
        return abs(value) < threshold ? 0 : value
    }
    
    public static func step(pan: Double, tilt: Double, x: Double, y: Double, speed: Double, dt: Double, threshold: Double) -> [Double] {
        let dx = deadZone(x, threshold: threshold)
        let dy = deadZone(y, threshold: threshold)
        let newPan = pan + dx * speed * dt
        let newTilt = tilt + dy * speed * dt
        return [min(1, max(0, newPan)), min(1, max(0, newTilt))]
    }
}