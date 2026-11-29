import Foundation

public enum SampleStats {
    public static func mean(_ values: [Double]) -> Double? {
        guard !values.isEmpty else { return nil }
        let sum = values.reduce(0, +)
        return sum / Double(values.count)
    }

    public static func median(_ values: [Double]) -> Double? {
        guard !values.isEmpty else { return nil }
        let sortedValues = values.sorted()
        let count = sortedValues.count
        if count % 2 == 1 {
            return sortedValues[count / 2]
        } else {
            let mid1 = sortedValues[count / 2 - 1]
            let mid2 = sortedValues[count / 2]
            return (mid1 + mid2) / 2
        }
    }

    public static func percentile(_ values: [Double], _ p: Double) -> Double? {
        guard !values.isEmpty else { return nil }
        let clampedP = max(0, min(100, p))
        let sortedValues = values.sorted()
        let n = Double(sortedValues.count)
        let rank = Int((clampedP / 100 * n).rounded(.up))
        let finalRank = max(1, rank)
        return sortedValues[finalRank - 1]
    }
}
