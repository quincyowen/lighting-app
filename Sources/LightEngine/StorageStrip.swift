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

    /// The strip sits at the bottom of the plot column. A drop at or below its top edge, including one that overshoots the window, lands in storage.
    public static func inStrip(y: Double, columnHeight: Double, stripHeight: Double) -> Bool {
        guard stripHeight > 0, columnHeight > stripHeight else { return false }
        return y >= columnHeight - stripHeight
    }

    /// View point inside the plot area, as fractions of the padded stage. Nil when the point is outside the plot.
    public static func plotFraction(x: Double, y: Double, plotWidth: Double, plotHeight: Double, pad: Double = 28) -> (x: Double, y: Double)? {
        guard plotWidth > pad * 2, plotHeight > pad * 2 else { return nil }
        guard x >= 0, y >= 0, x <= plotWidth, y <= plotHeight else { return nil }
        let nx = min(1, max(0, (x - pad) / (plotWidth - pad * 2)))
        let ny = min(1, max(0, 1 - (y - pad) / (plotHeight - pad * 2)))
        return (nx, ny)
    }

    /// Map a padded plot fraction back into the plot's data bounds (stage fractions or millimetres).
    public static func dataPoint(fractionX: Double, fractionY: Double, minX: Double, minY: Double, spanX: Double, spanY: Double) -> (x: Double, y: Double) {
        (minX + fractionX * spanX, minY + fractionY * spanY)
    }
}