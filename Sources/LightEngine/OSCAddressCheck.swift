import Foundation

public enum OSCAddressCheck {
    public static func isValid(_ address: String) -> Bool {
        guard address.hasPrefix("/"), address.count >= 2, !address.contains("//"), !address.hasSuffix("/") else { return false }
        let banned: Set<Character> = ["#", "*", ",", "?", "[", "]", "{", "}"]
        return address.unicodeScalars.allSatisfy { $0.value >= 0x21 && $0.value <= 0x7E } && !address.contains(where: { banned.contains($0) })
    }
}
