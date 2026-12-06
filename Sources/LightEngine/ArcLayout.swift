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
        guard count > 0 else {
            return []
        }
        
        let step: Double
        if abs(spanDegrees) >= 360 {
            step = spanDegrees / Double(count)
        } else {
            step = spanDegrees / Double(count - 1)
        }
        
        var points: [ArcPoint] = []
        for i in 0..<count {
            let angleDegrees = startDegrees + step * Double(i)
            let angleRadians = angleDegrees * .pi / 180.0
            let x = radius * cos(angleRadians)
            let y = radius * sin(angleRadians)
            points.append(ArcPoint(x: x, y: y))
        }
        
        return points
    }
}
