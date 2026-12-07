import Foundation

public enum OrbitDragMode: Equatable {
    case idle
    case orbit
    case pan
}

public struct OrbitController: Equatable {
    public var orbit: OrbitState
    public var target: [Double]
    public private(set) var mode: OrbitDragMode
    public var degreesPerPoint: Double
    public var unitsPerPoint: Double
    public var minRadius: Double
    public var maxRadius: Double
    
    public init(orbit: OrbitState, target: [Double]) {
        self.orbit = orbit
        self.target = target
        self.mode = .idle
        self.degreesPerPoint = 0.5
        self.unitsPerPoint = 0.01
        self.minRadius = 1
        self.maxRadius = 100
    }
    
    public mutating func begin(rightButton: Bool, shift: Bool) {
        mode = (rightButton || shift) ? .pan : .orbit
    }
    
    public mutating func drag(dx: Double, dy: Double) {
        switch mode {
        case .idle:
            break
        case .orbit:
            orbit = OrbitDragMath.drag(orbit, dx: dx, dy: dy, degreesPerPoint: degreesPerPoint)
        case .pan:
            target = CameraPan.pan(target: target, azimuthDegrees: orbit.azimuth, elevationDegrees: orbit.elevation, dx: dx, dy: dy, unitsPerPoint: unitsPerPoint * orbit.radius)
        }
    }
    
    public mutating func end() {
        mode = .idle
    }
    
    public mutating func scroll(steps: Double) {
        orbit = OrbitDragMath.zoom(orbit, steps: steps, factorPerStep: 0.9, minRadius: minRadius, maxRadius: maxRadius)
    }
}