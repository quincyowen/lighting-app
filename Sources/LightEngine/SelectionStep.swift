import Foundation

/// grandMA3 Next / Previous / All: step one fixture at a time through a selection. nil means all.
public enum SelectionStep {
    public static func step(count: Int, current: Int?, forward: Bool) -> Int? {
        guard count > 0 else { return nil }
        guard let current else { return forward ? 0 : count - 1 }
        return (current + (forward ? 1 : -1) + count) % count
    }

    public static func active(ids: [String], current: Int?) -> [String] {
        guard let current else { return ids }
        return ids.indices.contains(current) ? [ids[current]] : []
    }
}
