import Foundation

public enum DragRect {
    public static func rect(x0: Double, y0: Double, x1: Double, y1: Double) -> [Double] {
        let minX = min(x0, x1)
        let minY = min(y0, y1)
        let width = abs(x1 - x0)
        let height = abs(y1 - y0)
        return [minX, minY, width, height]
    }
}
