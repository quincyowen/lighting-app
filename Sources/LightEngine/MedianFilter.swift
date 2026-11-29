import Foundation

public struct MedianFilter {
    public let window: Int
    private var values: [Double] = []

    public init(window: Int = 5) {
        self.window = max(1, window)
    }

    public mutating func feed(_ value: Double) -> Double {
        if values.count == window {
            values.removeFirst()
        }
        values.append(value)
        let sortedValues = values.sorted()
        let count = sortedValues.count
        if count % 2 == 1 {
            return sortedValues[count / 2]
        } else {
            let mid1 = sortedValues[count / 2 - 1]
            let mid2 = sortedValues[count / 2]
            return (mid1 + mid2) / 2.0
        }
    }
}
