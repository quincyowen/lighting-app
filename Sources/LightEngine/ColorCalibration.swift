import Foundation

public enum ColorCalibration {
    public static func apply(_ rgb: [Double], matrix: [[Double]]) -> [Double] {
        // Check if matrix is valid (3 rows of 3 values)
        guard matrix.count == 3 &&
              matrix[0].count == 3 &&
              matrix[1].count == 3 &&
              matrix[2].count == 3 else {
            // Return input clamped to 0...1
            return rgb.map { max(0, min(1, $0)) }.prefix(3).map { $0 }
        }
        
        // Extract RGB values with default of 0 for missing values
        let r = rgb.count > 0 ? rgb[0] : 0
        let g = rgb.count > 1 ? rgb[1] : 0
        let b = rgb.count > 2 ? rgb[2] : 0
        
        // Apply matrix transformation
        var result: [Double] = []
        for i in 0..<3 {
            let value = matrix[i][0] * r + matrix[i][1] * g + matrix[i][2] * b
            result.append(max(0, min(1, value)))
        }
        
        return result
    }
    
    public static func gains(measuredWhite: [Double]) -> [Double] {
        // Check if we have exactly 3 values and all > 0
        guard measuredWhite.count == 3 &&
              measuredWhite[0] > 0 &&
              measuredWhite[1] > 0 &&
              measuredWhite[2] > 0 else {
            return [1, 1, 1]
        }
        
        // Find the smallest value
        let m = min(measuredWhite[0], measuredWhite[1], measuredWhite[2])
        
        // Calculate gains
        return [
            m / measuredWhite[0],
            m / measuredWhite[1],
            m / measuredWhite[2]
        ]
    }
}