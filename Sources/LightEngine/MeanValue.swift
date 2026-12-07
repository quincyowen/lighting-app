import Foundation

public enum MeanValue {
    public static func mean(_ xs: [Double]) -> Double? {
        let finiteValues = xs.filter { $0.isFinite }
        guard !finiteValues.isEmpty else { return nil }
        let sum = finiteValues.reduce(0, +)
        return sum / Double(finiteValues.count)
    }
}
