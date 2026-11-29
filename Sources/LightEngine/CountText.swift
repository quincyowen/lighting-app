import Foundation

public enum CountText {
    public static func count(_ n: Int, _ singular: String, plural: String? = nil) -> String {
        if n == 1 {
            return "1 \(singular)"
        } else {
            return "\(n) \(plural ?? singular + "s")"
        }
    }

    public static func list(_ items: [String]) -> String {
        switch items.count {
        case 0:
            return ""
        case 1:
            return items[0]
        case 2:
            return "\(items[0]) and \(items[1])"
        default:
            let allButLast = items.dropLast().joined(separator: ", ")
            let last = items.last!
            return "\(allButLast) and \(last)"
        }
    }
}
