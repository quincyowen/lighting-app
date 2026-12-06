import Foundation

public enum ExclusiveButtons {
    public static func press(_ pressed: String, active: [String], group: [String]) -> [String] {
        if active.contains(pressed) {
            return active.filter { $0 != pressed }
        } else {
            var result = active.filter { !group.contains($0) }
            result.append(pressed)
            return result
        }
    }
}
