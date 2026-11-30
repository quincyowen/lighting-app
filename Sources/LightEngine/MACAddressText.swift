import Foundation

public enum MACAddressText {
    public static func format(_ bytes: [UInt8]) -> String? {
        guard bytes.count == 6 else {
            return nil
        }
        return bytes.map { String(format: "%02X", $0) }.joined(separator: ":")
    }

    public static func parse(_ text: String) -> [UInt8]? {
        let trimmedText = text.trimmingCharacters(in: .whitespaces)
        let separator: Character
        if trimmedText.contains(":") {
            separator = ":"
        } else if trimmedText.contains("-") {
            separator = "-"
        } else {
            return nil
        }

        let components = trimmedText.components(separatedBy: separator)
        guard components.count == 6 else {
            return nil
        }

        return components.compactMap { UInt8($0, radix: 16) }
    }
}
