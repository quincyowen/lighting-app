import Foundation

public enum ListSummaryText {
    public static func text(_ items: [String], maxShown: Int, empty: String) -> String {
        let trimmedItems = items.map { $0.trimmingCharacters(in: .whitespaces) }
        let filteredItems = trimmedItems.filter { !$0.isEmpty }
        
        let shown = max(maxShown, 1)
        
        if filteredItems.isEmpty {
            return empty
        } else if filteredItems.count <= shown {
            return filteredItems.joined(separator: ", ")
        } else {
            let firstShown = filteredItems.prefix(shown).joined(separator: ", ")
            return "\(firstShown) +\(filteredItems.count - shown) more"
        }
    }
}
