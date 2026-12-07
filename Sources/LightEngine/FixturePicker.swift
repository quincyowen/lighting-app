import Foundation

public enum FixturePicker {
    public static func pick(x: Double, y: Double, eye: [Double], target: [Double], fovYDegrees: Double, width: Double, height: Double, positions: [[Double]], radius: Double) -> Int?
    {
        let dir = ScreenRay.direction(x: x, y: y, eye: eye, target: target, fovYDegrees: fovYDegrees, width: width, height: height)
        guard let dir else { return nil }
        
        var bestIndex: Int?
        var bestT: Double = .greatestFiniteMagnitude
        
        for i in positions.indices {
            // Skip invalid positions
            guard positions[i].count == 3 else { continue }
            
            let t = RaySphere.hit(origin: eye, direction: dir, center: positions[i], radius: radius)
            guard let t else { continue }
            
            // Keep the smallest t, with tie-breaking to lower index
            if t < bestT || bestIndex == nil {
                bestT = t
                bestIndex = i
            }
        }
        
        return bestIndex
    }
}