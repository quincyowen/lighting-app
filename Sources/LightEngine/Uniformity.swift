import Foundation

public enum Uniformity {
    public static func minOverAvg(_ lux: [Double]) -> Double {
        guard !lux.isEmpty else { return 0 }
        
        let sum = lux.reduce(0, +)
        let avg = sum / Double(lux.count)
        
        guard avg > 0 else { return 0 }
        
        return lux.min()! / avg
    }
    
    public static func maxOverMin(_ lux: [Double]) -> Double? {
        guard !lux.isEmpty else { return nil }
        
        guard let minLux = lux.min(), minLux > 0 else { return nil }
        
        return lux.max()! / minLux
    }
}
