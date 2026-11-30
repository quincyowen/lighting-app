import Foundation

public struct PopoverSpot: Equatable {
    public var side: String
    public var x: Double
    public var y: Double
    public init(side: String, x: Double, y: Double) {
        self.side = side
        self.x = x
        self.y = y
    }
}

public enum PopoverPlacement {
    /// anchor and bounds are [x, y, width, height] with y growing downward; size is [width, height].
    public static func place(anchor: [Double], size: [Double], bounds: [Double], gap: Double) -> PopoverSpot {
        // Check input validity
        guard anchor.count == 4 && bounds.count == 4 && size.count == 2 else {
            return PopoverSpot(side: "below", x: 0, y: 0)
        }
        
        let anchorX = anchor[0]
        let anchorY = anchor[1]
        let anchorWidth = anchor[2]
        let anchorHeight = anchor[3]
        let width = size[0]
        let height = size[1]
        let boundsX = bounds[0]
        let boundsY = bounds[1]
        let boundsWidth = bounds[2]
        let boundsHeight = bounds[3]
        
        let anchorMidX = anchorX + anchorWidth / 2
        let anchorMidY = anchorY + anchorHeight / 2
        let anchorMaxX = anchorX + anchorWidth
        let anchorMaxY = anchorY + anchorHeight
        let anchorMinX = anchorX
        let anchorMinY = anchorY
        
        // Try each side in order
        let sides = ["below", "above", "right", "left"]
        
        for side in sides {
            var x = 0.0
            var y = 0.0
            var fits = true
            
            switch side {
            case "below":
                x = anchorMidX - width / 2
                y = anchorMaxY + gap
                if y + height > boundsY + boundsHeight {
                    fits = false
                }
            case "above":
                x = anchorMidX - width / 2
                y = anchorMinY - gap - height
                if y < boundsY {
                    fits = false
                }
            case "right":
                x = anchorMaxX + gap
                y = anchorMidY - height / 2
                if x + width > boundsX + boundsWidth {
                    fits = false
                }
            case "left":
                x = anchorMinX - gap - width
                y = anchorMidY - height / 2
                if x < boundsX {
                    fits = false
                }
            default:
                fits = false
            }
            
            if fits {
                // Clamp to screen bounds
                let clampedX = max(boundsX, min(x, boundsX + boundsWidth - width))
                let clampedY = max(boundsY, min(y, boundsY + boundsHeight - height))
                
                return PopoverSpot(side: side, x: clampedX, y: clampedY)
            }
        }
        
        // Fallback to below if no side fits
        let fallbackX = anchorMidX - width / 2
        let fallbackY = anchorMaxY + gap
        let clampedFallbackX = max(boundsX, min(fallbackX, boundsX + boundsWidth - width))
        let clampedFallbackY = max(boundsY, min(fallbackY, boundsY + boundsHeight - height))
        
        return PopoverSpot(side: "below", x: clampedFallbackX, y: clampedFallbackY)
    }
}