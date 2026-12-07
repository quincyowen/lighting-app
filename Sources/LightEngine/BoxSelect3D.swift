import Foundation

public enum BoxSelect3D {
    public static func select(screen: [ScreenPos?], x0: Double, y0: Double, x1: Double, y1: Double) -> [Int] {
        let minX = min(x0, x1)
        let maxX = max(x0, x1)
        let minY = min(y0, y1)
        let maxY = max(y0, y1)
        
        // If it's a click (not a drag), return empty array
        if maxX - minX < 2 || maxY - minY < 2 {
            return []
        }
        
        var result: [Int] = []
        
        for (index, pos) in screen.enumerated() {
            if let position = pos, position.depth > 0 {
                let x = position.x
                let y = position.y
                
                // Check if the fixture is inside the rectangle (edges count as inside)
                if minX <= x && x <= maxX && minY <= y && y <= maxY {
                    result.append(index)
                }
            }
        }
        
        // Return results in ascending order (already sorted by enumeration)
        return result
    }
}