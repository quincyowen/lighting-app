import Foundation

public enum AudienceBlock {
    /// Seat centres [x, y], row by row from the front, left to right. origin is the front-left corner [x, y].
    public static func seats(rows: Int, cols: Int, origin: [Double], seatWidth: Double, rowDepth: Double, aisleEvery: Int, aisleWidth: Double) -> [[Double]] {
        // Return empty array for invalid input
        if rows < 1 || cols < 1 || origin.count < 2 {
            return []
        }
        
        var result: [[Double]] = []
        
        for r in 0..<rows {
            for c in 0..<cols {
                let aisles = aisleEvery > 0 ? c / aisleEvery : 0
                let x = origin[0] + (Double(c) + 0.5) * seatWidth + Double(aisles) * aisleWidth
                let y = origin[1] + (Double(r) + 0.5) * rowDepth
                result.append([x, y])
            }
        }
        
        return result
    }
    
    public static func width(cols: Int, seatWidth: Double, aisleEvery: Int, aisleWidth: Double) -> Double {
        if cols < 1 {
            return 0
        }
        
        let aisleCount = aisleEvery > 0 ? (cols - 1) / aisleEvery : 0
        return Double(cols) * seatWidth + Double(aisleCount) * aisleWidth
    }
}