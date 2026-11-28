import Foundation

public enum MatrixWiring {
    public static func index(x: Int, y: Int, width: Int, serpentine: Bool) -> Int {
        if width <= 0 {
            return 0
        }
        
        if serpentine && y % 2 == 1 {
            return y * width + (width - 1 - x)
        } else {
            return y * width + x
        }
    }
    
    public static func position(index: Int, width: Int, serpentine: Bool) -> [Int] {
        if width <= 0 {
            return [0, 0]
        }
        
        let y = index / width
        let r = index % width
        
        let x: Int
        if serpentine && y % 2 == 1 {
            x = width - 1 - r
        } else {
            x = r
        }
        
        return [x, y]
    }
}