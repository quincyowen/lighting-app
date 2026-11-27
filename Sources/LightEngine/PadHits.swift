import Foundation

public struct PadHit: Equatable {
    public var originCol: Int
    public var originRow: Int
    public var startTime: Double
    public init(originCol: Int, originRow: Int, startTime: Double) { self.originCol = originCol; self.originRow = originRow; self.startTime = startTime }
}

public struct PadHits: Equatable {
    public var cols: Int
    public var rows: Int
    public var speed: Double
    public var width: Double
    public var active: [PadHit]

    public init(cols: Int, rows: Int, speed: Double, width: Double) {
        self.cols = cols; self.rows = rows; self.speed = speed; self.width = width; self.active = []
    }

    public mutating func fire(originCol: Int, originRow: Int, at time: Double) {
        active.append(PadHit(originCol: originCol, originRow: originRow, startTime: time))
    }

    public func levels(at time: Double) -> [Double] {
        var out = Array(repeating: 0.0, count: cols * rows)
        for hit in active {
            let t = time - hit.startTime
            if t < 0 { continue }
            let v = SwipeChase.levels2D(cols: cols, rows: rows, originCol: hit.originCol, originRow: hit.originRow, speed: speed, width: width, t: t)
            for i in 0..<out.count where i < v.count { out[i] = max(out[i], v[i]) }
        }
        return out
    }

    public mutating func prune(at time: Double) {
        let w = width <= 0 ? 1 : width
        active = active.filter { hit in
            let t = time - hit.startTime
            if t < 0 { return true }   // not started yet: keep it
            let dc = max(hit.originCol, cols - 1 - hit.originCol)
            let dr = max(hit.originRow, rows - 1 - hit.originRow)
            let maxD = sqrt(Double(dc * dc + dr * dr))
            return !(speed * t - w > maxD)
        }
    }
}