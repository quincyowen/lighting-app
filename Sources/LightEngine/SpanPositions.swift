import Foundation

public enum SpanPositions {
    public static func between(count: Int, start: Double, end: Double) -> [Double] {
        guard count > 0 else { return [] }
        if count == 1 {
            return [(start + end) / 2]
        }
        var positions: [Double] = []
        for i in 0..<count {
            let position = start + (end - start) * Double(i) / Double(count - 1)
            positions.append(position)
        }
        return positions
    }

    public static func centered(count: Int, gap: Double, center: Double) -> [Double] {
        guard count > 0 else { return [] }
        let totalWidth = gap * Double(count - 1)
        let firstPosition = center - totalWidth / 2
        var positions: [Double] = []
        for i in 0..<count {
            let position = firstPosition + gap * Double(i)
            positions.append(position)
        }
        return positions
    }
}
