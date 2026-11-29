import Foundation

public enum PatchCSVImport {
    public struct Row: Equatable {
        public var name: String
        public var type: String
        public var mode: String
        public var universe: Int
        public var address: Int
        /// 1-based line in the sheet (the header is line 1).
        public var line: Int
        public init(name: String, type: String, mode: String, universe: Int, address: Int, line: Int) {
            self.name = name
            self.type = type
            self.mode = mode
            self.universe = universe
            self.address = address
            self.line = line
        }
    }
    
    public static func parse(_ rows: [[String]]) -> (rows: [Row], errors: [String]) {
        guard !rows.isEmpty else {
            return ([], ["missing column: name", "missing column: type", "missing column: address"])
        }
        
        let header = rows[0]
        let columnIndex: (String) -> Int? = { key in
            let keyLower = key.trimmingCharacters(in: .whitespaces).lowercased()
            for (index, cell) in header.enumerated() {
                let cellLower = cell.trimmingCharacters(in: .whitespaces).lowercased()
                switch keyLower {
                case "name", "label":
                    if cellLower == "name" || cellLower == "label" { return index }
                case "type", "fixture", "fixture type":
                    if cellLower == "type" || cellLower == "fixture" || cellLower == "fixture type" { return index }
                case "mode", "dmx mode":
                    if cellLower == "mode" || cellLower == "dmx mode" { return index }
                case "universe", "univ":
                    if cellLower == "universe" || cellLower == "univ" { return index }
                case "address", "addr", "dmx address", "start address":
                    if cellLower == "address" || cellLower == "addr" || cellLower == "dmx address" || cellLower == "start address" { return index }
                default:
                    break
                }
            }
            return nil
        }
        
        let nameColumn = columnIndex("name")
        let typeColumn = columnIndex("type")
        let modeColumn = columnIndex("mode")
        let universeColumn = columnIndex("universe")
        let addressColumn = columnIndex("address")
        
        var errors: [String] = []
        var parsedRows: [Row] = []
        
        // Check for missing columns
        if nameColumn == nil { errors.append("missing column: name") }
        if typeColumn == nil { errors.append("missing column: type") }
        if addressColumn == nil { errors.append("missing column: address") }
        
        if nameColumn == nil || typeColumn == nil || addressColumn == nil {
            return (parsedRows, errors)
        }
        
        // Process data rows
        for i in 1..<rows.count {
            let row = rows[i]
            
            // Skip empty rows
            let trimmedRow = row.map { $0.trimmingCharacters(in: .whitespaces) }
            if trimmedRow.allSatisfy({ $0.isEmpty }) {
                continue
            }
            
            let name = trimmedRow[safe: nameColumn!] ?? ""
            let type = trimmedRow[safe: typeColumn!] ?? ""
            let mode = modeColumn != nil ? (trimmedRow[safe: modeColumn!] ?? "") : ""
            
            // Check for empty name or type
            if name.isEmpty {
                errors.append("line \(i + 1): missing name")
                continue
            }
            if type.isEmpty {
                errors.append("line \(i + 1): missing type")
                continue
            }
            
            // Parse universe
            var universe = 1
            if let univCol = universeColumn,
               let cellValue = trimmedRow[safe: univCol],
               !cellValue.isEmpty {
                if let value = Int(cellValue), value >= 1 {
                    universe = value
                } else {
                    errors.append("line \(i + 1): bad universe '\(cellValue)'")
                    continue
                }
            }
            
            // Parse address
            let addressString = trimmedRow[safe: addressColumn!] ?? ""
            if let address = Int(addressString), (1...512).contains(address) {
                parsedRows.append(Row(name: name, type: type, mode: mode, universe: universe, address: address, line: i + 1))
            } else {
                errors.append("line \(i + 1): bad address '\(addressString)'")
            }
        }
        
        return (parsedRows, errors)
    }
}

// Extension to safely access array elements
extension Array {
    subscript(safe index: Int) -> Element? {
        guard index >= 0 && index < count else { return nil }
        return self[index]
    }
}