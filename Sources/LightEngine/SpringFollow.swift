import Foundation

public struct SpringFollow {
    public var position: Double
    public var velocity: Double
    
    public init(position: Double) {
        self.position = position
        self.velocity = 0
    }
    
    /// One semi-implicit Euler step toward target.
    public mutating func step(target: Double, stiffness: Double, damping: Double, dt: Double) {
        if dt <= 0 {
            return
        }
        
        let a = stiffness * (target - position) - damping * velocity
        velocity += a * dt
        position += velocity * dt
    }
    
    /// Steps until settled (or maxSteps steps were taken). Returns the number of steps taken.
    public mutating func settle(target: Double, stiffness: Double, damping: Double, dt: Double, maxSteps: Int) -> Int {
        var n = 0
        while n < maxSteps {
            if abs(position - target) < 0.001 && abs(velocity) < 0.001 {
                break
            }
            step(target: target, stiffness: stiffness, damping: damping, dt: dt)
            n += 1
        }
        return n
    }
}
