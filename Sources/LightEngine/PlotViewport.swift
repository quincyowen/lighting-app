import Foundation

public struct PlotViewport: Equatable {
    public var scale: Double
    public var offsetX: Double
    public var offsetY: Double
    public init(scale: Double = 1, offsetX: Double = 0, offsetY: Double = 0) {
        self.scale = scale
        self.offsetX = offsetX
        self.offsetY = offsetY
    }
    public func toScreen(x: Double, y: Double) -> (x: Double, y: Double) {
        return (x * scale + offsetX, y * scale + offsetY)
    }
    public func toWorld(x: Double, y: Double) -> (x: Double, y: Double) {
        return ((x - offsetX) / scale, (y - offsetY) / scale)
    }
    public static func fit(minX: Double, minY: Double, maxX: Double, maxY: Double, viewWidth: Double, viewHeight: Double, padding: Double = 20) -> PlotViewport {
        let w = maxX - minX
        let h = maxY - minY
        let aw = viewWidth - 2 * padding
        let ah = viewHeight - 2 * padding
        let cx = (minX + maxX) / 2
        let cy = (minY + maxY) / 2
        
        let s: Double
        if w <= 0 || h <= 0 || aw <= 0 || ah <= 0 {
            s = 1
        } else {
            s = min(aw / w, ah / h)
        }
        
        return PlotViewport(scale: s, offsetX: viewWidth / 2 - cx * s, offsetY: viewHeight / 2 - cy * s)
    }
    public func zoomed(by factor: Double, aboutX sx: Double, y sy: Double, minScale: Double = 0.05, maxScale: Double = 50) -> PlotViewport {
        let ns = (scale * factor).clamped(to: minScale...maxScale)
        let w = toWorld(x: sx, y: sy)
        return PlotViewport(scale: ns, offsetX: sx - w.x * ns, offsetY: sy - w.y * ns)
    }
}

extension Double {
    fileprivate func clamped(to range: ClosedRange<Double>) -> Double {
        return min(max(self, range.lowerBound), range.upperBound)
    }
}