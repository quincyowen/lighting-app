import Foundation

public enum StageGridSnap {
    /// Clamp to 0...1, then round to the nearest multiple of 1/divisions. divisions <= 0: clamp only.
    public static func snap(_ value: Double, divisions: Int) -> Double {
        let c = min(max(value, 0), 1)
        if divisions <= 0 {
            return c
        }
        return (c * Double(divisions)).rounded() / Double(divisions)
    }
    
    /// snap applied to x and y separately.
    public static func snap(x: Double, y: Double, divisions: Int) -> (x: Double, y: Double) {
        let snappedX = snap(x, divisions: divisions)
        let snappedY = snap(y, divisions: divisions)
        return (snappedX, snappedY)
    }
    
    /// 0-based grid cell of a point; (0, 0) when divisions <= 0.
    public static func cell(x: Double, y: Double, divisions: Int) -> (column: Int, row: Int) {
        if divisions <= 0 {
            return (0, 0)
        }
        
        let cX = min(max(x, 0), 1)
        let column = min(Int((cX * Double(divisions)).rounded(.down)), divisions - 1)
        
        let cY = min(max(y, 0), 1)
        let row = min(Int((cY * Double(divisions)).rounded(.down)), divisions - 1)
        
        return (column, row)
    }
}
