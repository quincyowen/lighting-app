import Foundation

public enum ZoomSteps {
    public static let levels: [Double] = [0.25, 0.5, 0.75, 1, 1.5, 2, 3, 4]
    
    public static func zoomIn(_ current: Double) -> Double {
        for level in levels {
            if level > current + 1e-9 {
                return level
            }
        }
        return levels.last!
    }
    
    public static func zoomOut(_ current: Double) -> Double {
        for level in levels.reversed() {
            if level < current - 1e-9 {
                return level
            }
        }
        return levels.first!
    }
    
    public static func fit(contentWidth: Double, contentHeight: Double, viewWidth: Double, viewHeight: Double) -> Double {
        if contentWidth <= 0 || contentHeight <= 0 {
            return 1
        }
        
        let target = min(viewWidth / contentWidth, viewHeight / contentHeight)
        
        for level in levels.reversed() {
            if level <= target + 1e-9 {
                return level
            }
        }
        return levels.first!
    }
    
    public static func label(_ zoom: Double) -> String {
        return "\(Int((zoom * 100).rounded()))%"
    }
}