import Foundation

public struct ScreenPos: Equatable {
    public var x: Double
    public var y: Double
    public var depth: Double
    public init(x: Double, y: Double, depth: Double) {
        self.x = x
        self.y = y
        self.depth = depth
    }
}

public enum PinholeProject {
    public static func project(point: [Double], eye: [Double], target: [Double], fovYDegrees: Double, width: Double, height: Double) -> ScreenPos? {
        // Validate input arrays
        guard point.count == 3 else { return nil }
        guard eye.count == 3 else { return nil }
        guard target.count == 3 else { return nil }
        
        // Validate dimensions
        guard width > 0 else { return nil }
        guard height > 0 else { return nil }
        guard fovYDegrees > 0 && fovYDegrees < 180 else { return nil }
        
        // Calculate camera basis vectors
        let forward = normalize(subtract(target, eye))
        let distance = magnitude(forward)
        if distance == 0 { return nil }
        
        let upVector = [0.0, 1.0, 0.0]
        let right = normalize(cross(forward, upVector))
        if magnitude(right) < 1e-9 { return nil }
        
        let cameraUp = cross(right, forward)
        
        // Calculate vector from eye to point
        let d = subtract(point, eye)
        let depth = dot(d, forward)
        if depth <= 0 { return nil }
        
        // Calculate screen coordinates
        let cx = dot(d, right)
        let cy = dot(d, cameraUp)
        
        let fovYRadians = fovYDegrees * .pi / 180
        let focal = (height / 2) / tan(fovYRadians / 2)
        
        let x = width / 2 + cx / depth * focal
        let y = height / 2 - cy / depth * focal
        
        return ScreenPos(x: x, y: y, depth: depth)
    }
    
    // Helper functions
    private static func subtract(_ a: [Double], _ b: [Double]) -> [Double] {
        return [a[0] - b[0], a[1] - b[1], a[2] - b[2]]
    }
    
    private static func normalize(_ vector: [Double]) -> [Double] {
        let mag = magnitude(vector)
        if mag == 0 { return vector }
        return [vector[0] / mag, vector[1] / mag, vector[2] / mag]
    }
    
    private static func magnitude(_ vector: [Double]) -> Double {
        return sqrt(vector[0] * vector[0] + vector[1] * vector[1] + vector[2] * vector[2])
    }
    
    private static func cross(_ a: [Double], _ b: [Double]) -> [Double] {
        return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
    }
    
    private static func dot(_ a: [Double], _ b: [Double]) -> Double {
        return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
    }
}