import Foundation

public enum ResizeAspect {
    /// Returns [width, height].
    public static func resized(width: Double, height: Double, dx: Double, dy: Double, lockAspect: Bool, minSize: Double) -> [Double] {
        var nw = width + dx
        var nh = height + dy
        
        // Only apply aspect locking if both dimensions are positive
        if lockAspect && width > 0 && height > 0 {
            let ratio = width / height
            
            // Determine which dimension changed more proportionally
            let dxRatio = abs(dx) / width
            let dyRatio = abs(dy) / height
            
            if dxRatio >= dyRatio {
                // Adjust height to maintain aspect ratio
                nh = nw / ratio
            } else {
                // Adjust width to maintain aspect ratio
                nw = nh * ratio
            }
            
            // Check if either dimension would go below minimum size
            if nw < minSize || nh < minSize {
                // Scale both dimensions to meet minimum size constraint
                let k = minSize / min(width, height)
                return [width * k, height * k]
            }
        }
        
        // Return the new dimensions, ensuring they don't go below minimum size
        return [max(minSize, nw), max(minSize, nh)]
    }
}