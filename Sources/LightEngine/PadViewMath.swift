import Foundation

public enum PadViewMath {
    public static func normalized(x: Double, y: Double, width: Double, height: Double) -> [Double] {
        if width <= 0 || height <= 0 {
            return [0, 0]
        }
        let nx = min(1, max(0, x / width))
        let ny = min(1, max(0, y / height))
        return [nx, ny]
    }
    
    public static func cellRect(col: Int, row: Int, cols: Int, rows: Int, width: Double, height: Double, gap: Double) -> [Double] {
        let cw = width / Double(cols)
        let ch = height / Double(rows)
        let x = Double(col) * cw + gap / 2
        let y = Double(row) * ch + gap / 2
        let w = max(0, cw - gap)
        let h = max(0, ch - gap)
        return [x, y, w, h]
    }
    
    public static func cellAt(x: Double, y: Double, cols: Int, rows: Int, width: Double, height: Double) -> Int {
        let n = normalized(x: x, y: y, width: width, height: height)
        let c = min(cols - 1, Int(n[0] * Double(cols)))
        let r = min(rows - 1, Int(n[1] * Double(rows)))
        return r * cols + c
    }
}