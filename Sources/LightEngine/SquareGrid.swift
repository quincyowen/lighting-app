import Foundation

public enum SquareGrid {
    /// [cols, rows]
    public static func size(count: Int) -> [Int] {
        if count <= 0 {
            return [0, 0]
        }
        let cols = Int(Double(count).squareRoot().rounded(.up))
        let rows = (count + cols - 1) / cols
        return [cols, rows]
    }
    
    /// [col, row], or nil when index is outside 0..<count.
    public static func cell(index: Int, count: Int) -> [Int]? {
        guard index >= 0 && index < count else {
            return nil
        }
        let cols = size(count: count)[0]
        return [index % cols, index / cols]
    }
}
