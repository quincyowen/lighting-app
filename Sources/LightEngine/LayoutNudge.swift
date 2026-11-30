import Foundation

public enum LayoutNudge {
    public enum Direction: CaseIterable { case left, right, up, down }
    public static func nudge(x: Double, y: Double, direction: Direction, shift: Bool, grid: Double = 8) -> (x: Double, y: Double) {
        var newX = x
        var newY = y
        
        switch direction {
        case .left:
            if shift, grid > 0 {
                newX = (ceil(x / grid) - 1) * grid
            } else {
                newX = x - 1
            }
        case .right:
            if shift, grid > 0 {
                newX = (floor(x / grid) + 1) * grid
            } else {
                newX = x + 1
            }
        case .up:
            if shift, grid > 0 {
                newY = (ceil(y / grid) - 1) * grid
            } else {
                newY = y - 1
            }
        case .down:
            if shift, grid > 0 {
                newY = (floor(y / grid) + 1) * grid
            } else {
                newY = y + 1
            }
        }
        
        return (newX, newY)
    }
    
    public static func clamped(x: Double, y: Double, width: Double, height: Double, boardWidth: Double, boardHeight: Double) -> (x: Double, y: Double) {
        let clampedX = min(max(0, x), max(0, boardWidth - width))
        let clampedY = min(max(0, y), max(0, boardHeight - height))
        return (clampedX, clampedY)
    }
}