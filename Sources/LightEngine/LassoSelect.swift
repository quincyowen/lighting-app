import Foundation

/// Lasso selection on the stage plot: even-odd point-in-polygon and the points inside.
public enum LassoSelect {
    public static func contains(polygon: [[Double]], x: Double, y: Double) -> Bool {
        let vertices = polygon.filter { $0.count >= 2 }
        guard vertices.count >= 3 else { return false }
        var inside = false
        var j = vertices.count - 1
        for i in vertices.indices {
            let xi = vertices[i][0], yi = vertices[i][1]
            let xj = vertices[j][0], yj = vertices[j][1]
            if (yi > y) != (yj > y), x < (xj - xi) * (y - yi) / (yj - yi) + xi {
                inside.toggle()
            }
            j = i
        }
        return inside
    }

    public static func select(points: [[Double]], polygon: [[Double]]) -> [Int] {
        points.indices.filter { points[$0].count >= 2 && contains(polygon: polygon, x: points[$0][0], y: points[$0][1]) }
    }
}
