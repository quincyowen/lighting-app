import Foundation

public enum PositionText {
    public static func text(index: Int, count: Int) -> String {
        if count <= 0 {
            return "0 of 0"
        } else if index < 0 || index >= count {
            return "- of \(count)"
        } else {
            return "\(index + 1) of \(count)"
        }
    }
}
