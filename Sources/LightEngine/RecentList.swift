import Foundation

public enum RecentList {
    public static func adding(_ list: [String], _ item: String, limit: Int) -> [String] {
        let filteredList = list.filter { $0 != item }
        let updatedList = [item] + filteredList
        return Array(updatedList.prefix(max(1, limit)))
    }

    public static func removingMissing(_ list: [String], existing: Set<String>) -> [String] {
        return list.filter { existing.contains($0) }
    }
}
