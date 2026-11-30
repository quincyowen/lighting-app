import Foundation

public enum FixtureShortName {
    public static let prefixes: [String] = [
        "clay paky ",
        "high end ",
        "chauvet professional ",
        "chauvet dj ",
        "martin ",
        "chauvet ",
        "robe ",
        "elation ",
        "ayrton ",
        "adj ",
        "glp ",
        "astera "
    ]

    public static func short(_ name: String) -> String {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        for prefix in prefixes {
            if trimmedName.lowercased().hasPrefix(prefix) {
                let rest = String(trimmedName.dropFirst(prefix.count)).trimmingCharacters(in: .whitespaces)
                if !rest.isEmpty {
                    return rest
                }
            }
        }
        return trimmedName
    }
}
