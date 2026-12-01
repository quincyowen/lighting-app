import Foundation

public enum PinchZoom {
    /// Transform: screen = world * scale + offset. Returns [newScale, newOffsetX, newOffsetY].
    public static func zoom(scale: Double, offset: [Double], anchor: [Double], factor: Double, minScale: Double, maxScale: Double) -> [Double] {
        // Check for invalid inputs
        if offset.count != 2 || anchor.count != 2 {
            return [scale, 0, 0]
        }
        
        // If scale or factor is invalid, return original values
        if scale <= 0 || factor <= 0 {
            return [scale, offset[0], offset[1]]
        }
        
        // Calculate min and max scale limits
        let lo = min(minScale, maxScale)
        let hi = max(minScale, maxScale)
        
        // Calculate new scale with limits
        let newScale = min(max(scale * factor, lo), hi)
        
        // Calculate world coordinates at the anchor point
        let worldX = (anchor[0] - offset[0]) / scale
        let worldY = (anchor[1] - offset[1]) / scale
        
        // Calculate new offset to keep the anchor point in place
        let newOffsetX = anchor[0] - worldX * newScale
        let newOffsetY = anchor[1] - worldY * newScale
        
        return [newScale, newOffsetX, newOffsetY]
    }
}