import Foundation

public enum FrameStep {
    public static func order(ids: [String], rects: [[Double]]) -> [String] {
        // Create tuples of (id, x, y) for sorting
        var sortedItems: [(id: String, x: Double, y: Double)] = []
        
        let count = min(ids.count, rects.count)
        for i in 0..<count {
            guard rects[i].count >= 2 else { continue }
            let x = rects[i][0]
            let y = rects[i][1]
            sortedItems.append((id: ids[i], x: x, y: y))
        }
        
        // Sort by y, then x, then id (all ascending)
        sortedItems.sort { item1, item2 in
            if item1.y != item2.y {
                return item1.y < item2.y
            }
            if item1.x != item2.x {
                return item1.x < item2.x
            }
            return item1.id < item2.id
        }
        
        // Return just the ids
        return sortedItems.map { $0.id }
    }
    
    public static func next(current: String?, order: [String], forward: Bool) -> String? {
        // If order is empty, return nil
        guard !order.isEmpty else { return nil }
        
        // If current is nil or not in order, return first or last based on forward direction
        guard let current = current, let index = order.firstIndex(of: current) else {
            return forward ? order.first : order.last
        }
        
        // Calculate next/previous index with wrap-around
        let count = order.count
        let newIndex = forward ? (index + 1) % count : (index - 1 + count) % count
        
        return order[newIndex]
    }
}