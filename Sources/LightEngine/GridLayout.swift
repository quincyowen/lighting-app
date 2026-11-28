import Foundation

public enum GridLayout {
    public static func cell(index: Int, columns: Int) -> [Int] {
        let c = max(1, columns)
        return [index / c, index % c]
    }
    
    public static func index(row: Int, column: Int, columns: Int) -> Int {
        let c = max(1, columns)
        return row * c + column
    }
    
    public static func rows(count: Int, columns: Int) -> Int {
        let c = max(1, columns)
        if count <= 0 {
            return 0
        }
        return (count + c - 1) / c
    }
}