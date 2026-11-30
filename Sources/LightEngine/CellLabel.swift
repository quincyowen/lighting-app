import Foundation

public enum CellLabel {
    public static func column(_ index: Int) -> String {
        guard index >= 0 else { return "" }
        
        var n = index + 1
        var result = ""
        
        while n > 0 {
            n -= 1
            let letter = Character(UnicodeScalar(65 + n % 26)!)
            result = String(letter) + result
            n /= 26
        }
        
        return result
    }
    
    public static func cell(row: Int, col: Int) -> String {
        guard row >= 0 && col >= 0 else { return "" }
        return column(col) + "\(row + 1)"
    }
}
