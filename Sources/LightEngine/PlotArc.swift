import Foundation

public enum PlotArc {
    /// count points [x, y] on a circle arc around (cx, cy), from startDegrees to endDegrees inclusive (0° = +x, counter-clockwise).
    public static func points(count: Int, cx: Double, cy: Double, radius: Double, startDegrees: Double, endDegrees: Double) -> [[Double]] {
        guard count > 0 else { return [] }
        
        var result: [[Double]] = []
        for i in 0..<count {
            let angle = count == 1 ? (startDegrees + endDegrees) / 2 : startDegrees + (endDegrees - startDegrees) * Double(i) / Double(count - 1)
            let radians = angle * Double.pi / 180
            let x = cx + radius * cos(radians)
            let y = cy + radius * sin(radians)
            result.append([x, y])
        }
        return result
    }
    
    /// count points [x, y] evenly from (x1, y1) to (x2, y2), inset by margin (a fraction of the length) at both ends.
    public static func line(count: Int, x1: Double, y1: Double, x2: Double, y2: Double, margin: Double = 0) -> [[Double]] {
        guard count > 0 else { return [] }
        
        let m = max(0, min(0.49, margin))
        var result: [[Double]] = []
        for i in 0..<count {
            let t = count == 1 ? 0.5 : m + (1 - 2 * m) * Double(i) / Double(count - 1)
            let x = x1 + (x2 - x1) * t
            let y = y1 + (y2 - y1) * t
            result.append([x, y])
        }
        return result
    }
}