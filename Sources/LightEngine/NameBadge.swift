import Foundation

public enum NameBadge {
    public static func initials(_ name: String) -> String {
        let words = name.split(whereSeparator: { $0 == " " || $0 == "-" || $0 == "_" })
        guard !words.isEmpty else {
            return "?"
        }
        
        let firstInitial = String(words[0].prefix(1)).uppercased()
        let secondInitial = words.count > 1 ? String(words[1].prefix(1)).uppercased() : ""
        
        return firstInitial + secondInitial
    }
}
