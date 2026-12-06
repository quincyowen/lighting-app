import Foundation

public enum StageCoordText {
    public static func text(x: Double, y: Double) -> String
    {
        let clampedX = min(max(x, 0), 1)
        let clampedY = min(max(y, 0), 1)
        
        let side: String
        if clampedX < 0.4 {
            side = "SL"
        } else if clampedX > 0.6 {
            side = "SR"
        } else {
            side = "C"
        }
        
        let depth: String
        if clampedY < 0.4 {
            depth = "US"
        } else if clampedY > 0.6 {
            depth = "DS"
        } else {
            depth = "MS"
        }
        
        return "\(side) \(Int((clampedX * 100).rounded()))% / \(depth) \(Int((clampedY * 100).rounded()))%"
    }
}