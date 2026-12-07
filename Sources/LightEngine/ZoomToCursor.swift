import Foundation

public struct ZoomResult: Equatable {
    public var target: [Double]
    public var radius: Double
    public init(target: [Double], radius: Double) {
        self.target = target
        self.radius = radius
    }
}

public enum ZoomToCursor {
    public static func zoom(target: [Double], radius: Double, cursor: [Double], factor: Double, minRadius: Double, maxRadius: Double) -> ZoomResult {
        // Check for valid inputs
        if target.count != 3 || cursor.count != 3 || radius <= 0 {
            let newRadius = min(max(radius * factor, minRadius), maxRadius)
            return ZoomResult(target: target, radius: newRadius)
        }
        
        // Calculate new radius with clamping
        let newRadius = min(max(radius * factor, minRadius), maxRadius)
        
        // Calculate scaling factor
        let s = newRadius / radius
        
        // Calculate new target
        var newTarget: [Double] = []
        for i in 0..<3 {
            let delta = target[i] - cursor[i]
            newTarget.append(cursor[i] + delta * s)
        }
        
        return ZoomResult(target: newTarget, radius: newRadius)
    }
}