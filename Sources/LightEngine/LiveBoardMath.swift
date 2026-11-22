import Foundation

public struct LiveTile: Equatable {
    public var id: String
    public var playbackID: String
    public var frame: String?
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double
    public var alwaysActive: Bool

    public init(
        id: String,
        playbackID: String,
        frame: String? = nil,
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        alwaysActive: Bool = false
    ) {
        self.id = id
        self.playbackID = playbackID
        self.frame = frame
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.alwaysActive = alwaysActive
    }
}

public enum LiveBoardMath {
    /// Background grid used while editing a live page. Touching snapped buttons stay exclusive.
    public static let grid: Double = 8

    public static func snap(_ value: Double, grid: Double = grid) -> Double {
        guard grid > 0 else { return value }
        return (value / grid).rounded() * grid
    }

    /// A free grid cell at the drop point, or the nearest cell that does not cover an existing button.
    public static func place(
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        occupied: [(x: Double, y: Double, width: Double, height: Double)]
    ) -> (Double, Double) {
        func hits(_ left: Double, _ top: Double) -> Bool {
            occupied.contains { other in
                left < other.x + other.width - 0.5
                    && left + width > other.x + 0.5
                    && top < other.y + other.height - 0.5
                    && top + height > other.y + 0.5
            }
        }
        let originX = snap(x)
        let originY = snap(y)
        if !hits(originX, originY) { return (originX, originY) }
        for ring in 1...40 {
            for step in -ring...ring {
                let tries = [
                    (originX + Double(step) * grid, originY + Double(ring) * grid),
                    (originX + Double(step) * grid, originY - Double(ring) * grid),
                    (originX + Double(ring) * grid, originY + Double(step) * grid),
                    (originX - Double(ring) * grid, originY + Double(step) * grid),
                ]
                if let open = tries.first(where: { !hits($0.0, $0.1) }) { return open }
            }
        }
        return (originX, originY)
    }

    /// Moves each name tag so its box does not cover another tag or another fixture.
    public static func labelOffsets(
        _ points: [(id: String, x: Double, y: Double)],
        labelWidth: Double = 34,
        labelHeight: Double = 12
    ) -> [String: (Double, Double)] {
        let shifts: [(Double, Double)] = [
            (0, 14), (0, -18), (22, 0), (-22, 0), (22, 14), (-22, 14),
            (0, 28), (36, -10), (-36, -10), (0, -32), (22, -18), (-22, -18),
        ]
        var placed: [(x: Double, y: Double, w: Double, h: Double)] = []
        var result: [String: (Double, Double)] = [:]
        let ordered = points.sorted { lhs, rhs in
            if abs(lhs.y - rhs.y) > 4 { return lhs.y < rhs.y }
            return lhs.x < rhs.x
        }
        for point in ordered {
            var best = shifts[0]
            var bestScore = Double.greatestFiniteMagnitude
            for shift in shifts {
                let rect = (x: point.x + shift.0 - labelWidth / 2, y: point.y + shift.1, w: labelWidth, h: labelHeight)
                var score = 0.0
                for other in placed {
                    let overlapX = min(rect.x + rect.w, other.x + other.w) - max(rect.x, other.x)
                    let overlapY = min(rect.y + rect.h, other.y + other.h) - max(rect.y, other.y)
                    if overlapX > 0 && overlapY > 0 { score += overlapX * overlapY }
                }
                for other in points where other.id != point.id {
                    if abs(other.x - (point.x + shift.0)) < 14 && abs(other.y - (point.y + shift.1)) < 10 {
                        score += 400
                    }
                }
                if score < bestScore {
                    bestScore = score
                    best = shift
                    if score == 0 { break }
                }
            }
            placed.append((x: point.x + best.0 - labelWidth / 2, y: point.y + best.1, w: labelWidth, h: labelHeight))
            result[point.id] = best
        }
        return result
    }

    /// Page priority outranks frame priority, which outranks button priority.
    public static func rank(page: Int, frame: Int, button: Int) -> Int {
        min(999_999, max(1, page * 10_000 + frame * 100 + button))
    }

    /// The winner is the highest page, then frame, then button priority. Equal ranks go to the latest activation.
    public static func winner(_ rows: [(id: String, page: Int, frame: Int, button: Int, serial: Int)]) -> String? {
        rows.max { lhs, rhs in
            if lhs.page != rhs.page { return lhs.page < rhs.page }
            if lhs.frame != rhs.frame { return lhs.frame < rhs.frame }
            if lhs.button != rhs.button { return lhs.button < rhs.button }
            return lhs.serial < rhs.serial
        }?.id
    }

    /// Buttons whose borders touch, and that share a frame (or both sit outside any frame), are one exclusive group.
    public static func exclusiveGroups(_ tiles: [LiveTile]) -> [[String]] {
        var parent = Array(tiles.indices)
        func find(_ index: Int) -> Int {
            var index = index
            while parent[index] != index {
                parent[index] = parent[parent[index]]
                index = parent[index]
            }
            return index
        }
        func unite(_ left: Int, _ right: Int) {
            let a = find(left)
            let b = find(right)
            if a != b { parent[b] = a }
        }
        for left in tiles.indices {
            for right in tiles.indices where right > left {
                guard tiles[left].frame == tiles[right].frame, touches(tiles[left], tiles[right]) else { continue }
                unite(left, right)
            }
        }
        var groups: [Int: [String]] = [:]
        for index in tiles.indices {
            groups[find(index), default: []].append(tiles[index].playbackID)
        }
        return groups.values.filter { $0.count > 1 }
    }

    public static func siblings(of playbackID: String, in tiles: [LiveTile]) -> [String] {
        exclusiveGroups(tiles).first { $0.contains(playbackID) }?.filter { $0 != playbackID } ?? []
    }

    public static func touches(_ left: LiveTile, _ right: LiveTile) -> Bool {
        let gap = 1.5
        return left.x <= right.x + right.width + gap
            && right.x <= left.x + left.width + gap
            && left.y <= right.y + right.height + gap
            && right.y <= left.y + left.height + gap
    }
}
