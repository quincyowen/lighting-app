import Foundation

public struct ArcPoint: Equatable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

public enum ArcLayout {
    public static func points(count: Int, radius: Double, startDegrees: Double, spanDegrees: Double) -> [ArcPoint] {
        if count <= 0 { return [] }
        var step = 0.0
        if count > 1 {
            step = abs(spanDegrees) >= 360 ? spanDegrees / Double(count) : spanDegrees / Double(count - 1)
        }
        var out: [ArcPoint] = []
        for i in 0..<count {
            let a = (startDegrees + step * Double(i)) * .pi / 180
            out.append(ArcPoint(x: radius * cos(a), y: radius * sin(a)))
        }
        return out
    }
}
