import Foundation

public enum OSCPadSize {
    public static func string(length: Int) -> Int {
        let maxLength = max(length, 0)
        return (maxLength / 4 + 1) * 4
    }
    
    public static func blob(length: Int) -> Int {
        let maxLength = max(length, 0)
        return (maxLength + 3) / 4 * 4
    }
}
