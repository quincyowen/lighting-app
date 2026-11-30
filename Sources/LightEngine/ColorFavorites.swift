import Foundation

public struct ColorFavorites: Equatable {
    public struct RGB: Equatable {
        public let r: Double
        public let g: Double
        public let b: Double
        public init(r: Double, g: Double, b: Double) {
            self.r = r
            self.g = g
            self.b = b
        }
    }
    public let capacity: Int
    public private(set) var colors: [RGB]
    public init(capacity: Int) {
        self.capacity = max(1, capacity)
        self.colors = []
    }
    public mutating func add(_ c: RGB) {
        // Remove any existing color whose r, g and b are each within 0.001 of c
        colors.removeAll { existing in
            abs(existing.r - c.r) <= 0.001 &&
            abs(existing.g - c.g) <= 0.001 &&
            abs(existing.b - c.b) <= 0.001
        }
        
        // Insert c at index 0
        colors.insert(c, at: 0)
        
        // Drop colors past capacity
        if colors.count > capacity {
            colors.removeLast()
        }
    }
    public mutating func remove(at index: Int) {
        guard index >= 0 && index < colors.count else {
            return
        }
        colors.remove(at: index)
    }
    public func slot(_ index: Int) -> RGB? {
        guard index >= 0 && index < colors.count else {
            return nil
        }
        return colors[index]
    }
}