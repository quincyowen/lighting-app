import Foundation

public enum EmitterSolve {
    /// [X, Y, Z] from chromaticity x, y and luminance Y; nil if y <= 0.
    public static func xyz(x: Double, y: Double, luminance: Double) -> [Double]? {
        guard y > 0 else { return nil }
        
        let X = x * luminance / y
        let Y = luminance
        let Z = (1 - x - y) * luminance / y
        
        return [X, Y, Z]
    }
    
    /// emitters: three [X, Y, Z] measurements at full. Levels l with l0*e0 + l1*e1 + l2*e2 = target, or nil.
    public static func levels(emitters: [[Double]], target: [Double]) -> [Double]? {
        guard emitters.count == 3,
              emitters[0].count == 3,
              emitters[1].count == 3,
              emitters[2].count == 3,
              target.count == 3 else {
            return nil
        }
        
        // Create matrix M with emitters as columns
        let M = [
            [emitters[0][0], emitters[1][0], emitters[2][0]],
            [emitters[0][1], emitters[1][1], emitters[2][1]],
            [emitters[0][2], emitters[1][2], emitters[2][2]]
        ]
        
        // Calculate determinant using the formula for 3x3 matrix
        let detM = M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) -
                   M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0]) +
                   M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0])
        
        // If determinant is near zero, system is singular
        guard abs(detM) > 1e-12 else { return nil }
        
        // Apply Cramer's rule to solve for levels
        let l0 = det3(
            [target[0], M[0][1], M[0][2]],
            [target[1], M[1][1], M[1][2]],
            [target[2], M[2][1], M[2][2]]
        ) / detM
        
        let l1 = det3(
            [M[0][0], target[0], M[0][2]],
            [M[1][0], target[1], M[1][2]],
            [M[2][0], target[2], M[2][2]]
        ) / detM
        
        let l2 = det3(
            [M[0][0], M[0][1], target[0]],
            [M[1][0], M[1][1], target[1]],
            [M[2][0], M[2][1], target[2]]
        ) / detM
        
        return [l0, l1, l2]
    }
    
    /// Helper function to calculate determinant of 3x3 matrix
    private static func det3(_ a: [Double], _ b: [Double], _ c: [Double]) -> Double {
        return a[0] * (b[1] * c[2] - b[2] * c[1]) -
               a[1] * (b[0] * c[2] - b[2] * c[0]) +
               a[2] * (b[0] * c[1] - b[1] * c[0])
    }
    
    /// nil if any level < -1e-9; otherwise tiny negatives → 0 and, if the largest level > 1, divide all by it.
    public static func fit(_ levels: [Double]) -> [Double]? {
        guard !levels.isEmpty else { return [] }
        
        // Check for negative values below threshold
        for level in levels {
            if level < -1e-9 {
                return nil
            }
        }
        
        // Replace tiny negatives with 0
        var adjustedLevels = levels.map { level in
            return level < 0 ? 0 : level
        }
        
        // Find maximum level
        let maxLevel = adjustedLevels.max() ?? 0
        
        // If maximum is > 1, normalize all values
        if maxLevel > 1 {
            adjustedLevels = adjustedLevels.map { $0 / maxLevel }
        }
        
        return adjustedLevels
    }
}