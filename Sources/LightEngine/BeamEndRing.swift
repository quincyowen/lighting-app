import Foundation

public enum BeamEndRing {
    public static func points(apex: [Double], direction: [Double], length: Double, beamAngleDegrees: Double, segments: Int) -> [[Double]] {
        // Validate inputs
        guard apex.count == 3 && direction.count == 3 else { return [] }
        guard direction[0] != 0 || direction[1] != 0 || direction[2] != 0 else { return [] }
        guard length > 0 else { return [] }
        guard beamAngleDegrees > 0 && beamAngleDegrees < 180 else { return [] }
        guard segments >= 3 else { return [] }
        
        // Normalize direction
        let directionLength = (direction[0] * direction[0] + direction[1] * direction[1] + direction[2] * direction[2]).squareRoot()
        let d0 = direction[0] / directionLength
        let d1 = direction[1] / directionLength
        let d2 = direction[2] / directionLength
        
        // Calculate center point
        let c0 = apex[0] + d0 * length
        let c1 = apex[1] + d1 * length
        let c2 = apex[2] + d2 * length
        
        // Calculate radius
        let radius = length * tan(beamAngleDegrees * Double.pi / 180 / 2)
        
        // Calculate helper vector for cross product
        let h0 = abs(d1) < 0.99 ? 0.0 : 1.0
        let h1 = abs(d1) < 0.99 ? 1.0 : 0.0
        let h2 = 0.0
        
        // Calculate orthogonal vectors a and b
        let a0 = d1 * h2 - d2 * h1
        let a1 = d2 * h0 - d0 * h2
        let a2 = d0 * h1 - d1 * h0
        
        let aLength = (a0 * a0 + a1 * a1 + a2 * a2).squareRoot()
        let a0n = a0 / aLength
        let a1n = a1 / aLength
        let a2n = a2 / aLength
        
        let b0 = d1 * a2n - d2 * a1n
        let b1 = d2 * a0n - d0 * a2n
        let b2 = d0 * a1n - d1 * a0n
        
        // Generate points
        var result: [[Double]] = []
        for k in 0..<segments {
            let theta = 2.0 * Double.pi * Double(k) / Double(segments)
            let cosTheta = cos(theta)
            let sinTheta = sin(theta)
            let point = [
                c0 + (a0n * cosTheta + b0 * sinTheta) * radius,
                c1 + (a1n * cosTheta + b1 * sinTheta) * radius,
                c2 + (a2n * cosTheta + b2 * sinTheta) * radius
            ]
            result.append(point)
        }
        
        return result
    }
}