import Foundation

public enum PadCompose {
    public static func levels(state: PadState, hits: PadHits, at time: Double) -> [Double] {
        let h = hits.levels(at: time)
        return state.levels.enumerated().map { i, v in max(v, i < h.count ? h[i] : 0) }
    }
    
    public static func handleRelease(startX: Double, startY: Double, endX: Double, endY: Double, duration: Double, at time: Double, hits: inout PadHits) -> Bool {
        let kind = SwipeGesture.classify(startX: startX, startY: startY, endX: endX, endY: endY, duration: duration)
        if kind == .none {
            return false
        }
        let c = PadGrid.cell(x: startX, y: startY, cols: hits.cols, rows: hits.rows)
        hits.fire(originCol: c.col, originRow: c.row, at: time)
        return true
    }
}