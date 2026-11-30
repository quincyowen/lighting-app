import Foundation

public enum PageMiniMap {
    /// rects are [x, y, w, h]; returns one mapped rect per input ([] for invalid ones).
    public static func fit(_ rects: [[Double]], width: Double, height: Double, padding: Double) -> [[Double]] {
        // If no rects, return empty array
        guard !rects.isEmpty else {
            return []
        }
        
        // Find valid rects (exactly 4 values, with w >= 0 and h >= 0)
        var validRects: [[Double]] = []
        for rect in rects {
            if rect.count == 4 && rect[2] >= 0 && rect[3] >= 0 {
                validRects.append(rect)
            }
        }
        
        // If no valid rects, return empty array with same count as input
        if validRects.isEmpty {
            return Array(repeating: [], count: rects.count)
        }
        
        // Calculate bounds of valid rects
        let minX = validRects.map { $0[0] }.min() ?? 0
        let minY = validRects.map { $0[1] }.min() ?? 0
        let maxX = validRects.map { $0[0] + $0[2] }.max() ?? 0
        let maxY = validRects.map { $0[1] + $0[3] }.max() ?? 0
        
        let bw = maxX - minX
        let bh = maxY - minY
        
        // Calculate available area
        let aw = width - 2 * padding
        let ah = height - 2 * padding
        
        // Calculate scale factor
        let s: Double
        if bw > 0 && bh > 0 {
            s = min(aw / bw, ah / bh)
        } else {
            s = 1.0
        }
        
        // Calculate offset to center the content
        let ox = (width - bw * s) / 2
        let oy = (height - bh * s) / 2
        
        // Map each rect
        var result: [[Double]] = []
        for rect in rects {
            if rect.count == 4 && rect[2] >= 0 && rect[3] >= 0 {
                let x = rect[0]
                let y = rect[1]
                let w = rect[2]
                let h = rect[3]
                
                result.append([
                    ox + (x - minX) * s,
                    oy + (y - minY) * s,
                    w * s,
                    h * s
                ])
            } else {
                result.append([])
            }
        }
        
        return result
    }
    
    /// Index of the topmost (highest index) mapped rect containing the point.
    public static func hit(_ rects: [[Double]], width: Double, height: Double, padding: Double, x: Double, y: Double) -> Int? {
        // First get the mapped rects
        let mappedRects = fit(rects, width: width, height: height, padding: padding)
        
        // Check from last index down to first (topmost first)
        for (index, mappedRect) in mappedRects.enumerated().reversed() {
            // Skip invalid rects
            guard !mappedRect.isEmpty && mappedRect.count == 4 else {
                continue
            }
            
            let mx = mappedRect[0]
            let my = mappedRect[1]
            let mw = mappedRect[2]
            let mh = mappedRect[3]
            
            // Check if point is inside the rect
            if mx <= x && x <= mx + mw && my <= y && y <= my + mh {
                return index
            }
        }
        
        return nil
    }
}