import Foundation

public enum ColorTemp {
    public static func mired(_ kelvin: Double) -> Double {
        return kelvin <= 0 ? 0 : 1_000_000 / kelvin
    }
    
    public static func shift(from: Double, to: Double) -> Double {
        return mired(to) - mired(from)
    }
    
    public static func slider(kelvin: Double, minK: Double, maxK: Double) -> Double {
        if maxK <= minK {
            return 0
        }
        return min(1, max(0, (kelvin - minK) / (maxK - minK)))
    }
}