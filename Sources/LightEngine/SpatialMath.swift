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

    /// Unit direction. Angle 0 points stage right, 90 points downstage. Elevation 0 stays in the floor plan. Elevation 90 points from the floor toward the truss.
    public static func direction(angleDegrees: Double, elevationDegrees: Double) -> Point {
        let azimuth = angleDegrees * .pi / 180
        let elevation = elevationDegrees * .pi / 180
        let flat = cos(elevation)
        return Point(x: cos(azimuth) * flat, y: sin(azimuth) * flat, z: sin(elevation))
    }

    public static func arrowEnd(origin: Point, angleDegrees: Double, elevationDegrees: Double, length: Double) -> Point {
        let axis = direction(angleDegrees: angleDegrees, elevationDegrees: elevationDegrees)
        return Point(x: origin.x + axis.x * length, y: origin.y + axis.y * length, z: origin.z + axis.z * length)
    }

    /// 0 at the low end of the projection, 1 at the high end. Elevation 0 ignores height, so older floor-plan sweeps stay the same.
    public static func linear(_ points: [Point], angleDegrees: Double, elevationDegrees: Double = 0) -> [Double] {
        let axis = direction(angleDegrees: angleDegrees, elevationDegrees: elevationDegrees)
        let projected = points.map { $0.x * axis.x + $0.y * axis.y + $0.z * axis.z }
        return normalize(projected)
    }

    /// 0 at the origin, 1 at the farthest point in the floor plan. Height is ignored.
    public static func radial(_ points: [Point], origin: Point) -> [Double] {
        normalize(points.map { hypot($0.x - origin.x, $0.y - origin.y) })
    }

    /// 0 at the origin, 1 at the farthest point in the room, including height.
    public static func spherical(_ points: [Point], origin: Point) -> [Double] {
        normalize(points.map { distance($0, origin) })
    }

    /// 0...1 once around `direction` as the axis. Elevation 90 is a vertical axis, so the sweep is a clock on the floor.
    public static func clock(_ points: [Point], origin: Point, angleDegrees: Double, elevationDegrees: Double) -> [Double] {
        let axis = direction(angleDegrees: angleDegrees, elevationDegrees: elevationDegrees)
        let helper = abs(axis.z) < 0.9 ? Point(x: 0, y: 0, z: 1) : Point(x: 1, y: 0, z: 0)
        let u = normalize(cross(helper, axis))
        let v = cross(axis, u)
        return points.map { point in
            let delta = Point(x: point.x - origin.x, y: point.y - origin.y, z: point.z - origin.z)
            var turns = atan2(dot(delta, v), dot(delta, u)) / (2 * .pi)
            if turns < 0 { turns += 1 }
            return turns
        }
    }

    /// Clock angle plus distance from the origin, so the wave walks outward as it turns.
    public static func spiral(_ points: [Point], origin: Point, angleDegrees: Double, elevationDegrees: Double) -> [Double] {
        let angle = clock(points, origin: origin, angleDegrees: angleDegrees, elevationDegrees: elevationDegrees)
        let radius = spherical(points, origin: origin)
        return zip(angle, radius).map { wrap($0 * 0.5 + $1 * 0.5) }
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

    private static func normalize(_ values: [Double]) -> [Double] {
        guard let low = values.min(), let high = values.max(), high - low > 0.001 else {
            return values.map { _ in 0 }
        }
        let span = high - low
        return values.map { ($0 - low) / span }
    }

    private static func wrap(_ value: Double) -> Double {
        let wrapped = value - floor(value)
        return wrapped == 0 && value > 0 ? 1 : wrapped
    }

    private static func dot(_ a: Point, _ b: Point) -> Double {
        a.x * b.x + a.y * b.y + a.z * b.z
    }

    private static func cross(_ a: Point, _ b: Point) -> Point {
        Point(
            x: a.y * b.z - a.z * b.y,
            y: a.z * b.x - a.x * b.z,
            z: a.x * b.y - a.y * b.x
        )
    }

    private static func normalize(_ point: Point) -> Point {
        let length = distance(point, Point(x: 0, y: 0, z: 0))
        guard length > 0.000_001 else { return Point(x: 1, y: 0, z: 0) }
        return Point(x: point.x / length, y: point.y / length, z: point.z / length)
    }

    private static func distance(_ a: Point, _ b: Point) -> Double {
        let dx = a.x - b.x
        let dy = a.y - b.y
        let dz = a.z - b.z
        return sqrt(dx * dx + dy * dy + dz * dz)
    }
}
