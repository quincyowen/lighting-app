import Foundation

public enum RowCluster {
    /// points: fixture name → [x, y]. Rows front (small y) to back.
    public static func rows(_ points: [String: [Double]], tolerance: Double) -> [[String]] {
        let tol = max(0, tolerance)
        
        // Filter out points with fewer than 2 values
        let validPoints = points.filter { $0.value.count >= 2 }
        
        // Sort by y, then x, then name
        let sortedPoints = validPoints.sorted { point1, point2 in
            let y1 = point1.value[1]
            let y2 = point2.value[1]
            
            if y1 != y2 {
                return y1 < y2
            }
            
            let x1 = point1.value[0]
            let x2 = point2.value[0]
            
            if x1 != x2 {
                return x1 < x2
            }
            
            return point1.key < point2.key
        }
        
        var rows: [[String]] = []
        var currentRow: [String] = []
        var currentStartY: Double?
        
        for point in sortedPoints {
            let name = point.key
            let y = point.value[1]
            
            // If this is the first point, start a new row
            if currentStartY == nil {
                currentStartY = y
                currentRow.append(name)
            } else {
                // Check if we need to start a new row
                if y - currentStartY! > tol {
                    // Start a new row
                    rows.append(currentRow)
                    currentRow = [name]
                    currentStartY = y
                } else {
                    // Continue current row
                    currentRow.append(name)
                }
            }
        }
        
        // Add the last row if it exists
        if !currentRow.isEmpty {
            rows.append(currentRow)
        }
        
        // Within each row, sort by x then name
        return rows.map { row in
            row.sorted { name1, name2 in
                let point1 = points[name1]!
                let point2 = points[name2]!
                
                if point1[0] != point2[0] {
                    return point1[0] < point2[0]
                }
                
                return name1 < name2
            }
        }
    }
}