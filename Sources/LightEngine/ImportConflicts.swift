import Foundation

public enum ImportConflicts {
    /// Final name for each incoming item, "" when it is skipped. policy: "skip", "replace" or "rename".
    public static func resolve(incoming: [String], existing: [String], policy: String) -> [String] {
        var taken = Set(existing.map { $0.lowercased() })
        var result: [String] = []
        
        for name in incoming {
            let lowerName = name.lowercased()
            if !taken.contains(lowerName) {
                taken.insert(lowerName)
                result.append(name)
            } else {
                switch policy {
                case "skip":
                    result.append("")
                case "replace":
                    result.append(name)
                default: // rename and any other policy
                    var newName = name
                    var n = 2
                    while taken.contains(newName.lowercased()) {
                        newName = "\(name) (\(n))"
                        n += 1
                    }
                    taken.insert(newName.lowercased())
                    result.append(newName)
                }
            }
        }
        
        return result
    }
}