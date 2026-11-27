import Foundation

public struct PadPoint: Equatable {
    public var x: Double   // 0...1, left to right
    public var y: Double   // 0...1, top to bottom
    public init(x: Double, y: Double) { self.x = x; self.y = y }
}

public struct PadCell: Equatable {
    public var col: Int
    public var row: Int
    public init(col: Int, row: Int) { self.col = col; self.row = row }
}

public enum PadGrid {
    public static func cell(x: Double, y: Double, cols: Int, rows: Int) -> PadCell {
        let clampedX = max(0, min(1, x))
        let clampedY = max(0, min(1, y))
        let col = min(cols - 1, Int(clampedX * Double(cols)))
        let row = min(rows - 1, Int(clampedY * Double(rows)))
        return PadCell(col: col, row: row)
    }
    
    public static func index(_ cell: PadCell, cols: Int) -> Int {
        return cell.row * cols + cell.col
    }
    
    public static func brush(x: Double, y: Double, radius: Double, cols: Int, rows: Int) -> [Double] {
        let output = Array(repeating: 0.0, count: cols * rows)
        if radius <= 0 {
            let cell = PadGrid.cell(x: x, y: y, cols: cols, rows: rows)
            let index = PadGrid.index(cell, cols: cols)
            var out = output
            out[index] = 1
            return out
        }
        
        var out = output
        for row in 0..<rows {
            for col in 0..<cols {
                let cx = (Double(col) + 0.5) / Double(cols)
                let cy = (Double(row) + 0.5) / Double(rows)
                let d = sqrt((cx - x)*(cx - x) + (cy - y)*(cy - y))
                let value = max(0, 1 - d / radius)
                let i = row * cols + col
                out[i] = max(out[i], value)
            }
        }
        return out
    }
    
    public static func stroke(_ points: [PadPoint], radius: Double, cols: Int, rows: Int) -> [Double] {
        if points.isEmpty {
            return Array(repeating: 0.0, count: cols * rows)
        }
        
        var result = Array(repeating: 0.0, count: cols * rows)
        for point in points {
            let brushValues = PadGrid.brush(x: point.x, y: point.y, radius: radius, cols: cols, rows: rows)
            for i in 0..<brushValues.count {
                result[i] = max(result[i], brushValues[i])
            }
        }
        return result
    }
}