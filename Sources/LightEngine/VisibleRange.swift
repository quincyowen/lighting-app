import Foundation

public enum VisibleRange {
    public static func rows(count: Int, rowHeight: Double, offset: Double, height: Double, overscan: Int) -> Range<Int> {
        if count <= 0 || rowHeight <= 0 || height <= 0 {
            return 0..<0
        }
        
        let o = max(0, offset)
        let extra = max(0, overscan)
        
        let first = Int(floor(o / rowHeight))
        let last = Int(ceil((o + height) / rowHeight))
        
        let upper = min(count, last + extra)
        let lower = min(max(0, first - extra), upper)
        
        return lower..<upper
    }
    
    public static func offsetToReveal(row: Int, rowHeight: Double, offset: Double, height: Double) -> Double {
        if rowHeight <= 0 {
            return offset
        }
        
        let top = Double(row) * rowHeight
        let bottom = top + rowHeight
        
        if top < offset {
            return top
        } else if bottom > offset + height {
            return bottom - height
        } else {
            return offset
        }
    }
}