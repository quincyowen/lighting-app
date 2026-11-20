import Foundation

public enum GroupChange: Equatable {
    /// Replace the attribute with one value.
    case absolute(Double)
    /// Add a value to whatever is there now.
    case relative(Double)
    /// Spread from the first fixture to the last.
    case fan(from: Double, to: Double)
}

/// Ordered groups, grids, fans, and effect phase. This is the surface a later MCP or Stream Deck call can use.
public enum GroupMath {
    public static func orderedMembers(_ group: Group, groups: [String: Group]) -> [String] {
        var seen: Set<String> = []
        var output: [String] = []
        walk(group.id, groups: groups, trail: [], seen: &seen, output: &output)
        return output
    }

    public static func orderedMembers(_ ids: [String], groups: [String: Group]) -> [String] {
        var seen: Set<String> = []
        var output: [String] = []
        for id in ids {
            walk(id, groups: groups, trail: [], seen: &seen, output: &output)
        }
        return output
    }

    /// Row-major cells. Columns come from the stored grid, or from the count when the grid is absent.
    public static func grid(_ group: Group) -> [(id: String, column: Int, row: Int)] {
        let columns = max(1, group.grid?.columns ?? group.fixtureIDs.count)
        return group.fixtureIDs.enumerated().map { index, id in
            (id, index % columns, index / columns)
        }
    }

    public static func adjust(members: [String], change: GroupChange, current: [String: Double]) -> [String: Double] {
        guard !members.isEmpty else { return [:] }
        var result: [String: Double] = [:]
        for (index, id) in members.enumerated() {
            let now = current[id] ?? 0
            let value: Double
            switch change {
            case .absolute(let next):
                value = next
            case .relative(let delta):
                value = now + delta
            case .fan(let from, let to):
                let span = members.count == 1 ? 0 : Double(index) / Double(members.count - 1)
                value = from + (to - from) * span
            }
            result[id] = min(1, max(0, value))
        }
        return result
    }

    /// Phase for each selected fixture. Direction, wings, blocks, and groups-of-N reshape the index before spread is applied.
    public static func phaseOffsets(
        count: Int,
        phase: Double,
        spread: Double,
        direction: Int,
        wings: Int,
        blocks: Int,
        groupsOf: Int
    ) -> [Double] {
        guard count > 0 else { return [] }
        return (0..<count).map { position in
            var index = direction < 0 ? count - 1 - position : position
            if groupsOf > 1 { index = index / groupsOf }
            if blocks > 1 {
                let size = max(1, count / blocks)
                index = index % size
            }
            if wings >= 2 {
                let span = max(1, count / wings)
                let local = index % max(1, span * 2)
                index = local < span ? local : max(0, span * 2 - 1 - local)
            }
            return phase + Double(index) * spread
        }
    }

    /// Drop fixtures that no longer exist. Order, color, grid, and nested groups stay.
    public static func keepingExisting(_ group: Group, fixtureIDs: Set<String>) -> Group {
        var copy = group
        copy.fixtureIDs = group.fixtureIDs.filter { fixtureIDs.contains($0) }
        return copy
    }

    static func containsCycle(_ id: String, groups: [String: Group]) -> Bool {
        var trail: Set<String> = []
        func visit(_ current: String) -> Bool {
            guard let group = groups[current] else { return false }
            if !trail.insert(current).inserted { return true }
            for child in group.childGroupIDs where visit(child) { return true }
            trail.remove(current)
            return false
        }
        return visit(id)
    }

    private static func walk(
        _ id: String,
        groups: [String: Group],
        trail: Set<String>,
        seen: inout Set<String>,
        output: inout [String]
    ) {
        guard let group = groups[id], !trail.contains(id) else { return }
        var trail = trail
        trail.insert(id)
        for fixture in group.fixtureIDs where seen.insert(fixture).inserted {
            output.append(fixture)
        }
        for child in group.childGroupIDs {
            walk(child, groups: groups, trail: trail, seen: &seen, output: &output)
        }
    }
}
