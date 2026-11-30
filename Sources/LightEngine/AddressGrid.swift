import Foundation

public enum AddressGrid {
    public static func cell(address: Int, columns: Int = 32) -> (row: Int, column: Int)?
    {
        guard address >= 1 && address <= 512 && columns >= 1 else {
            return nil
        }
        
        let i = address - 1
        return (i / columns, i % columns)
    }
    
    public static func address(row: Int, column: Int, columns: Int = 32) -> Int?
    {
        guard columns >= 1 && row >= 0 && column < columns else {
            return nil
        }
        
        let a = row * columns + column + 1
        return a > 512 ? nil : a
    }
    
    /// [row, column] for each address in address..<(address + footprint) that lies in 1...512.
    public static func cells(address: Int, footprint: Int, columns: Int = 32) -> [[Int]]
    {
        guard columns >= 1 && footprint >= 1 else {
            return []
        }
        
        var result: [[Int]] = []
        let endAddress = address + footprint
        
        for a in address..<endAddress {
            if a >= 1 && a <= 512 {
                let row = (a - 1) / columns
                let column = (a - 1) % columns
                result.append([row, column])
            }
        }
        
        return result
    }
}