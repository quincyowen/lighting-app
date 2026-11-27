import Foundation

public struct PadState: Equatable {
    public var cols: Int
    public var rows: Int
    public var halfLife: Double
    public var levels: [Double]
    
    public init(cols: Int, rows: Int, halfLife: Double) {
        self.cols = cols
        self.rows = rows
        self.halfLife = halfLife
        self.levels = Array(repeating: 0, count: cols * rows)
    }
    
    public mutating func paint(_ stroke: [Double]) {
        levels = TrailDecay.addStroke(levels, stroke)
    }
    
    public mutating func tick(dt: Double) {
        levels = TrailDecay.decay(levels, dt: dt, halfLife: halfLife)
    }
    
    public mutating func clear() {
        levels = Array(repeating: 0, count: cols * rows)
    }
    
    public func colors(_ palette: PadPalette) -> [PadRGB] {
        levels.map { palette.color(level: $0).scaled($0) }
    }
    
    public func intensities(base: [Double], master: Double, mode: PadMergeMode) -> [Double] {
        PadLayerMerge.merge(base: base, pad: levels, master: master, mode: mode)
    }
}