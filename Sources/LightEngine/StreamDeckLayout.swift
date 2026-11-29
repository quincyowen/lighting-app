import Foundation

public enum StreamDeckLayout {
    public enum Model: String, CaseIterable { case mini, original, xl, plus, neo }
    
    public static func grid(_ model: Model) -> (columns: Int, rows: Int) {
        switch model {
        case .mini: return (3, 2)
        case .original: return (5, 3)
        case .xl: return (8, 4)
        case .plus: return (4, 2)
        case .neo: return (4, 2)
        }
    }
    
    public static func keyCount(_ model: Model) -> Int {
        let grid = StreamDeckLayout.grid(model)
        return grid.columns * grid.rows
    }
    
    public static func position(key: Int, model: Model) -> (row: Int, column: Int)? {
        let count = StreamDeckLayout.keyCount(model)
        if key < 0 || key >= count {
            return nil
        }
        
        let grid = StreamDeckLayout.grid(model)
        return (key / grid.columns, key % grid.columns)
    }
    
    public static func key(row: Int, column: Int, model: Model) -> Int? {
        let grid = StreamDeckLayout.grid(model)
        if row < 0 || row >= grid.rows || column < 0 || column >= grid.columns {
            return nil
        }
        
        return row * grid.columns + column
    }
    
    public static func pageCount(buttonCount: Int, model: Model) -> Int {
        let perPage = StreamDeckLayout.keyCount(model) - 2
        if buttonCount <= StreamDeckLayout.keyCount(model) {
            return 1
        }
        return max(1, Int(ceil(Double(buttonCount) / Double(perPage))))
    }
    
    public static func page(of buttonIndex: Int, buttonCount: Int, model: Model) -> (page: Int, key: Int)? {
        if buttonIndex < 0 || buttonIndex >= buttonCount {
            return nil
        }
        
        let perPage = StreamDeckLayout.keyCount(model) - 2
        return (buttonIndex / perPage, buttonIndex % perPage)
    }
    
    /// Keys used for page back / next, or [] when everything fits on one page.
    public static func navigationKeys(buttonCount: Int, model: Model) -> [Int] {
        if buttonCount <= StreamDeckLayout.keyCount(model) {
            return []
        }
        
        let count = StreamDeckLayout.keyCount(model)
        return [count - 2, count - 1]
    }
}