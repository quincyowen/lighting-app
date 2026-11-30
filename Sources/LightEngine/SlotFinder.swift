import Foundation

public enum SlotFinder {
    /// occupied: [col, row, width, height] rects. Returns [col, row] or nil.
    public static func firstFit(cols: Int, rows: Int, occupied: [[Int]], width: Int, height: Int) -> [Int]? {
        // Handle invalid dimensions
        if width < 1 || height < 1 || width > cols || height > rows {
            return nil
        }
        
        // Filter valid occupied rectangles
        let validOccupied = occupied.filter { rect in
            rect.count == 4 && rect[2] >= 1 && rect[3] >= 1
        }
        
        // Scan for first available spot
        for row in 0...(rows - height) {
            for col in 0...(cols - width) {
                let candidateRect = [col, row, width, height]
                
                // Check if this spot overlaps with any occupied rectangle
                var overlaps = false
                for occupiedRect in validOccupied {
                    let ax = candidateRect[0]
                    let ay = candidateRect[1]
                    let aw = candidateRect[2]
                    let ah = candidateRect[3]
                    
                    let bx = occupiedRect[0]
                    let by = occupiedRect[1]
                    let bw = occupiedRect[2]
                    let bh = occupiedRect[3]
                    
                    // Check if rectangles overlap
                    if ax < bx + bw && bx < ax + aw && ay < by + bh && by < ay + ah {
                        overlaps = true
                        break
                    }
                }
                
                // If no overlap found, return this position
                if !overlaps {
                    return [col, row]
                }
            }
        }
        
        // No spot found
        return nil
    }
}