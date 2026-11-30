import Foundation

public enum OrdinalText {
    public static func ordinal(_ n: Int) -> String {
        let a = abs(n)
        let suffix: String
        if a % 100 >= 11 && a % 100 <= 13 {
            suffix = "th"
        } else {
            switch a % 10 {
            case 1:
                suffix = "st"
            case 2:
                suffix = "nd"
            case 3:
                suffix = "rd"
            default:
                suffix = "th"
            }
        }
        return "\(n)\(suffix)"
    }
}
