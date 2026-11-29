import Foundation

public enum StorageStrip {
    public struct Item: Equatable {
        public let id: String
        public let number: Int
        public init(id: String, number: Int) {
            self.id = id
            self.number = number
        }
    }
    /// Fixtures not yet placed on the plot, ordered by fixture number, then id.
    public static func unplaced(_ items: [Item], placed: Set<String>) -> [Item] {
        return items.filter { !placed.contains($0.id) }.sorted { item1, item2 in
            if item1.number != item2.number {
                return item1.number < item2.number
            }
            return item1.id < item2.id
        }
    }
    public static func slotX(_ index: Int, origin: Double, slotWidth: Double, gap: Double) -> Double {
        return origin + Double(index) * (slotWidth + gap)
    }
    /// Slot under x, or nil outside every slot (the gap between slots is outside).
    public static func slot(atX x: Double, count: Int, origin: Double, slotWidth: Double, gap: Double) -> Int? {
        if count < 1 || slotWidth <= 0 {
            return nil
        }
        let rel = x - origin
        if rel < 0 {
            return nil
        }
        let pitch = slotWidth + gap
        let i = Int(rel / pitch)
        if i >= count {
            return nil
        }
        let within = rel - Double(i) * pitch
        if within < slotWidth {
            return i
        } else {
            return nil
        }
    }
}