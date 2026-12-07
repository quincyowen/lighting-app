import Foundation

public enum OSCLevelFromByte {
    public static func level(_ value: Int) -> Double {
        return Double(min(max(value, 0), 255)) / 255
    }
}
