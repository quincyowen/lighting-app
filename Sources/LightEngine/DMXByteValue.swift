import Foundation

public enum DMXByteValue {
    public static func byte(_ value: Double) -> Int {
        let v = min(max(value, 0), 1)
        return Int((v * 255).rounded())
    }
}
