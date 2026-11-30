import Foundation

public enum PinMask {
    public static func sanitize(_ input: String, maxLength: Int) -> String {
        String(input.filter { $0.isASCII && $0.isNumber }.prefix(max(0, maxLength)))
    }
    public static func masked(_ pin: String) -> String { String(repeating: "•", count: pin.count) }
    public static func isComplete(_ pin: String, length: Int) -> Bool {
        length > 0 && pin.count == length && pin.allSatisfy { $0.isASCII && $0.isNumber }
    }
}
