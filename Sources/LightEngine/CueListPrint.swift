import Foundation

public enum CueListPrint {
    public static func lines(_ rows: [[String]]) -> [String] {
        // Handle empty input
        guard !rows.isEmpty else {
            return []
        }
        
        // Determine the maximum number of columns
        let maxColumns = rows.map { $0.count }.max() ?? 0
        
        // Pad rows to have the same number of columns
        let paddedRows = rows.map { row in
            var paddedRow = row
            while paddedRow.count < maxColumns {
                paddedRow.append("")
            }
            return paddedRow
        }
        
        // Calculate column widths (maximum character count per column)
        var columnWidths: [Int] = Array(repeating: 0, count: maxColumns)
        for row in paddedRows {
            for (index, cell) in row.enumerated() {
                columnWidths[index] = max(columnWidths[index], cell.count)
            }
        }
        
        // Build result lines
        var result: [String] = []
        for row in paddedRows {
            var lineComponents: [String] = []
            for (index, cell) in row.enumerated() {
                let width = columnWidths[index]
                if index == 0 {
                    // First column is right-aligned
                    let padding = String(repeating: " ", count: width - cell.count)
                    lineComponents.append(padding + cell)
                } else {
                    // Other columns are left-aligned
                    lineComponents.append(cell + String(repeating: " ", count: width - cell.count))
                }
            }
            // Join with two spaces and remove trailing spaces
            let line = lineComponents.joined(separator: "  ").replacingOccurrences(of: "\\s+$", with: "", options: .regularExpression)
            result.append(line)
        }
        
        return result
    }
}