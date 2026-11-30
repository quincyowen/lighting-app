import Foundation

public struct PatchRow: Equatable {
    public var id: Int
    public var name: String
    public var universe: Int
    public var address: Int
    public var type: String
    public init(id: Int, name: String, universe: Int, address: Int, type: String) {
        self.id = id
        self.name = name
        self.universe = universe
        self.address = address
        self.type = type
    }
}

public enum PatchSort {
    /// column: "id", "name", "address" or "type". Unknown columns sort by id.
    public static func sorted(_ rows: [PatchRow], by column: String, ascending: Bool) -> [PatchRow] {
        var sortedRows = rows
        
        // Create a stable sort using a custom comparator function
        sortedRows.sort { row1, row2 in
            // Handle the comparison based on column type
            switch column.lowercased() {
            case "id":
                if row1.id != row2.id {
                    return ascending ? (row1.id < row2.id) : (row1.id > row2.id)
                }
                // If ids are equal, maintain original order (stable sort)
                return false
                
            case "name":
                let name1 = row1.name.lowercased()
                let name2 = row2.name.lowercased()
                if name1 != name2 {
                    return ascending ? (name1 < name2) : (name1 > name2)
                }
                // If names are equal, sort by id
                return row1.id < row2.id
                
            case "address":
                // For address sorting, compare universe first then address
                if row1.universe != row2.universe {
                    return ascending ? (row1.universe < row2.universe) : (row1.universe > row2.universe)
                }
                if row1.address != row2.address {
                    return ascending ? (row1.address < row2.address) : (row1.address > row2.address)
                }
                // If addresses are equal, sort by id
                return row1.id < row2.id
                
            case "type":
                let type1 = row1.type.lowercased()
                let type2 = row2.type.lowercased()
                if type1 != type2 {
                    return ascending ? (type1 < type2) : (type1 > type2)
                }
                // If types are equal, sort by id
                return row1.id < row2.id
                
            default:
                // Unknown columns sort by id
                if row1.id != row2.id {
                    return ascending ? (row1.id < row2.id) : (row1.id > row2.id)
                }
                // If ids are equal, maintain original order (stable sort)
                return false
            }
        }
        
        return sortedRows
    }
}