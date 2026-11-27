import Foundation

public enum SwipeKind: Equatable { case none, left, right, up, down }

public enum SwipeGesture {
    public static func classify(startX: Double, startY: Double, endX: Double, endY: Double, duration: Double, minDistance: Double = 0.15, maxDuration: Double = 0.25) -> SwipeKind
    {
        let dx = endX - startX
        let dy = endY - startY
        let dist = sqrt(dx * dx + dy * dy)
        
        if duration <= 0 || duration > maxDuration || dist < minDistance {
            return .none
        }
        
        if abs(dx) >= abs(dy) {
            return dx > 0 ? .right : .left
        } else {
            return dy > 0 ? .down : .up
        }
    }
    
    public static func isTap(startX: Double, startY: Double, endX: Double, endY: Double, duration: Double) -> Bool
    {
        let dx = endX - startX
        let dy = endY - startY
        let dist = sqrt(dx * dx + dy * dy)
        
        return dist < 0.03 && duration > 0 && duration <= 0.3
    }
}