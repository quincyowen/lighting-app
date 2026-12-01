import Foundation

public enum LabelPlacement {
    /// points: label anchors [x, y] (y grows downward). size: label [width, height].
    /// For each point: chosen position 0 = right, 1 = left, 2 = above, 3 = below; -1 if none fits.
    public static func place(points: [[Double]], size: [Double], gap: Double) -> [Int] {
        // Check if size has exactly 2 values
        guard size.count == 2 else {
            return points.map { _ in -1 }
        }
        
        let width = size[0]
        let height = size[1]
        
        // If any point doesn't have exactly 2 values, return -1 for that point
        let validPoints = points.map { point in
            point.count == 2 ? [point[0], point[1]] : nil
        }
        
        var result: [Int] = []
        var placedRects: [[Double]] = [] // [x, y, w, h]
        
        for point in validPoints {
            // If point is invalid (nil), add -1 to result
            guard let px = point?.first, let py = point?.last else {
                result.append(-1)
                continue
            }
            
            // Calculate candidate rectangles for each position (right, left, above, below)
            let candidates: [[Double]] = [
                [px + gap, py - height / 2, width, height],     // right
                [px - gap - width, py - height / 2, width, height], // left
                [px - width / 2, py - gap - height, width, height], // above
                [px - width / 2, py + gap, width, height]        // below
            ]
            
            var placed = false
            
            // Try each candidate position in order
            for (index, candidate) in candidates.enumerated() {
                let x1 = candidate[0]
                let y1 = candidate[1]
                let w1 = candidate[2]
                let h1 = candidate[3]
                
                // Check if this candidate overlaps with any already placed rectangle
                var overlaps = false
                
                for rect in placedRects {
                    let x2 = rect[0]
                    let y2 = rect[1]
                    let w2 = rect[2]
                    let h2 = rect[3]
                    
                    // Rectangles overlap if they intersect (touching edges don't count as overlapping)
                    if x1 < x2 + w2 && x2 < x1 + w1 && y1 < y2 + h2 && y2 < y1 + h1 {
                        overlaps = true
                        break
                    }
                }
                
                // If no overlap, place the label here
                if !overlaps {
                    placedRects.append([x1, y1, w1, h1])
                    result.append(index)
                    placed = true
                    break
                }
            }
            
            // If no candidate position was available, mark as -1
            if !placed {
                result.append(-1)
            }
        }
        
        return result
    }
}