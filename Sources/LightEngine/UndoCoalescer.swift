import Foundation

public struct UndoCoalescer {
    private var lastKey: String?
    private var lastTime: Double?
    private var groupStartTime: Double?
    private let window: Double
    private let maxSpan: Double
    
    public init(window: Double = 0.75, maxSpan: Double = 5) {
        self.window = window
        self.maxSpan = maxSpan
    }
    
    /// True when this edit should start a new undo step; false when it merges into the previous one.
    public mutating func shouldRecord(key: String, time: Double) -> Bool {
        let isNew = lastKey == nil
        let keyChanged = lastKey != nil && lastKey != key
        let timeMovedBackward = lastTime != nil && time < lastTime!
        let timeExceedsWindow = lastTime != nil && time - lastTime! > window
        let spanExceedsMax = groupStartTime != nil && time - groupStartTime! > maxSpan
        
        let shouldStartNewStep = isNew || keyChanged || timeMovedBackward || timeExceedsWindow || spanExceedsMax
        
        if shouldStartNewStep {
            groupStartTime = time
        }
        
        lastKey = key
        lastTime = time
        
        return shouldStartNewStep
    }
    
    /// The next edit always starts a new step (call on mouse-up, focus change, Save).
    public mutating func breakGroup() {
        lastKey = nil
        lastTime = nil
        groupStartTime = nil
    }
}