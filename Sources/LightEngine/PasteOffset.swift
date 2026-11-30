import Foundation

public enum PasteOffset {
    /// [dx, dy] for the n-th paste (1 = first paste).
    public static func offset(paste n: Int, step: [Double]) -> [Double] {
        let sx = step.count > 0 ? step[0] : 0
        let sy = step.count > 1 ? step[1] : 0
        if n < 1 {
            return [0, 0]
        } else {
            return [sx * Double(n), sy * Double(n)]
        }
    }
    
    /// Where the n-th paste of a point lands inside a stage of size [width, height].
    public static func position(_ point: [Double], paste n: Int, step: [Double], stage: [Double]) -> [Double] {
        if point.count < 2 || stage.count < 2 {
            return point
        }
        let offset = self.offset(paste: n, step: step)
        let p = [point[0] + offset[0], point[1] + offset[1]]
        if p[0] < 0 || p[0] > stage[0] || p[1] < 0 || p[1] > stage[1] {
            return point
        } else {
            return p
        }
    }
}
