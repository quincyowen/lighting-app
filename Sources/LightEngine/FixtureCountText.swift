import Foundation

public enum FixtureCountText {
    public static func text(_ count: Int, noun: String) -> String {
        let n = max(count, 0)
        if n == 1 {
            return "1 \(noun)"
        } else {
            return "\(n) \(noun)s"
        }
    }
}