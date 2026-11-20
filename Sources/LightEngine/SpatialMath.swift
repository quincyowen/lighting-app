import Foundation

/// Spatial effects sample real venue positions. Patch order does not matter.
public enum SpatialMath {
    public struct Point: Equatable {
        public var x: Double
        public var y: Double
        public var z: Double

        public init(x: Double, y: Double, z: Double) {
            self.x = x
            self.y = y
            self.z = z
        }

        public init(_ pose: VenuePose) {
            self.init(x: pose.xMM, y: pose.yMM, z: pose.zMM)
        }
    }

    /// 0 at the low end of the projection, 1 at the high end. Angle 0 is stage left to right. Angle 90 is upstage to downstage.
    public static func linear(_ points: [Point], angleDegrees: Double) -> [Double] {
        let radians = angleDegrees * .pi / 180
        let axisX = cos(radians)
        let axisY = sin(radians)
        let projected = points.map { $0.x * axisX + $0.y * axisY }
        guard let low = projected.min(), let high = projected.max(), high - low > 0.001 else {
            return points.map { _ in 0 }
        }
        let span = high - low
        return projected.map { ($0 - low) / span }
    }

    /// 0 at the origin, 1 at the farthest selected point.
    public static func radial(_ points: [Point], origin: Point) -> [Double] {
        let distances = points.map { distance($0, origin) }
        let high = distances.max() ?? 0
        guard high > 0.001 else { return points.map { _ in 0 } }
        return distances.map { $0 / high }
    }

    public static func centroid(_ points: [Point]) -> Point {
        guard !points.isEmpty else { return Point(x: 0, y: 0, z: 0) }
        let count = Double(points.count)
        return Point(
            x: points.reduce(0) { $0 + $1.x } / count,
            y: points.reduce(0) { $0 + $1.y } / count,
            z: points.reduce(0) { $0 + $1.z } / count
        )
    }

    /// Bright band of `width` (0...1 of the selection) traveling with the cycle. Direction below zero runs the other way.
    public static func band(coordinate: Double, cycle: Double, width: Double, direction: Int) -> Double {
        let width = min(1, max(0.01, width))
        let along = min(1, max(0, direction < 0 ? 1 - coordinate : coordinate))
        let head = cycle - floor(cycle)
        let behind = head - along
        if behind < 0 || behind >= width { return 0 }
        return 1 - behind / width
    }

    public static func gradient(
        coordinate: Double,
        cycle: Double,
        colors: [(Double, Double, Double)],
        width: Double,
        direction: Int
    ) -> (Double, Double, Double) {
        let palette = colors.isEmpty ? [(1.0, 1.0, 1.0)] : colors
        guard palette.count > 1 else { return palette[0] }
        let travel = (direction < 0 ? 1 - coordinate : coordinate) / max(width, 0.01) + cycle
        var t = travel - floor(travel)
        if t == 0, travel > 0 { t = 1 }
        let scaled = t * Double(palette.count - 1)
        let slot = min(palette.count - 2, max(0, Int(floor(scaled))))
        let mix = scaled - Double(slot)
        let a = palette[slot]
        let b = palette[slot + 1]
        return (a.0 + (b.0 - a.0) * mix, a.1 + (b.1 - a.1) * mix, a.2 + (b.2 - a.2) * mix)
    }

    /// Row-major pixels projected onto the selection's plan. Width is how much of the width one copy of the image covers.
    public static func imageSample(
        _ point: Point,
        points: [Point],
        columns: Int,
        pixels: [(Double, Double, Double)],
        cycle: Double,
        width: Double,
        direction: Int
    ) -> (Double, Double, Double) {
        let columns = max(1, columns)
        let rows = max(1, pixels.count / columns)
        guard !pixels.isEmpty else { return (1, 1, 1) }
        let minX = points.map(\.x).min() ?? 0
        let maxX = points.map(\.x).max() ?? 1
        let minY = points.map(\.y).min() ?? 0
        let maxY = points.map(\.y).max() ?? 1
        var u = min(0.999, max(0, (point.x - minX) / max(maxX - minX, 0.001)))
        let v = min(0.999, max(0, (point.y - minY) / max(maxY - minY, 0.001)))
        if direction < 0 { u = 1 - u }
        u = u / max(width, 0.01) + cycle
        u -= floor(u)
        let column = min(columns - 1, max(0, Int(u * Double(columns))))
        let row = min(rows - 1, max(0, Int(v * Double(rows))))
        let index = min(pixels.count - 1, row * columns + column)
        return pixels[index]
    }

    private static func distance(_ a: Point, _ b: Point) -> Double {
        let dx = a.x - b.x
        let dy = a.y - b.y
        let dz = a.z - b.z
        return sqrt(dx * dx + dy * dy + dz * dz)
    }
}
