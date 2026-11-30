import Foundation

public struct DragGate {
    public var threshold: Double
    public private(set) var isDragging: Bool
    private var startX: Double?
    private var startY: Double?
    
    public init(threshold: Double = 3) {
        self.threshold = threshold
        self.isDragging = false
    }
    
    public mutating func begin(x: Double, y: Double) {
        self.startX = x
        self.startY = y
        self.isDragging = false
    }
    
    /// true once the pointer is more than threshold from the start point; stays true until end().
    public mutating func move(x: Double, y: Double) -> Bool {
        guard let startX = self.startX, let startY = self.startY else {
            return false
        }
        
        if self.isDragging {
            return true
        }
        
        let dx = x - startX
        let dy = y - startY
        let distance = sqrt(dx * dx + dy * dy)
        
        if distance > self.threshold {
            self.isDragging = true
        }
        
        return self.isDragging
    }
    
    /// Returns whether this press was a drag (false = a click) and resets.
    public mutating func end() -> Bool {
        let was = self.isDragging
        self.startX = nil
        self.startY = nil
        self.isDragging = false
        return was
    }
}