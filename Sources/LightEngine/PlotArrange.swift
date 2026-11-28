import Foundation

public enum PlotArrange {
    public static func distribute(_ values: [Double]) -> [Double] {
        let n = values.count
        if n < 3 { return values }
        
        let lo = values.min()!
        let hi = values.max()!
        
        // Create array of (value, index) pairs and sort by value then index
        let indexedValues = values.enumerated().map { (value: $0.element, index: $0.offset) }
        let sortedIndexedValues = indexedValues.sorted { (a, b) in
            if a.value == b.value {
                return a.index < b.index
            }
            return a.value < b.value
        }
        
        // Create result array with distributed values
        var result = values
        for (k, item) in sortedIndexedValues.enumerated() {
            let newValue = lo + (hi - lo) * Double(k) / Double(n - 1)
            result[item.index] = newValue
        }
        
        return result
    }
    
    public static func align(_ values: [Double], to edge: String) -> [Double] {
        if values.isEmpty { return [] }
        
        let minVal = values.min()!
        let maxVal = values.max()!
        
        switch edge {
        case "min":
            return Array(repeating: minVal, count: values.count)
        case "max":
            return Array(repeating: maxVal, count: values.count)
        case "center":
            let center = (minVal + maxVal) / 2
            return Array(repeating: center, count: values.count)
        default:
            return values
        }
    }
}