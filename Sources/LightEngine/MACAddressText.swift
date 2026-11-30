import Foundation

public enum MACAddressText {
    public static func format(_ bytes: [UInt8]) -> String? {
        guard bytes.count == 6 else { return nil }
        return bytes.map { String(format: "%02X", $0) }.joined(separator: ":")
    }
    public static func parse(_ text: String) -> [UInt8]? {
        let t = text.trimmingCharacters(in: .whitespaces)
        let sep = t.contains(":") ? ":" : "-"
        let parts = t.components(separatedBy: sep)
        guard parts.count == 6 else { return nil }
        var out: [UInt8] = []
        for p in parts {
            guard p.count == 2, p.allSatisfy({ $0.isHexDigit }), let v = UInt8(p, radix: 16) else { return nil }
            out.append(v)
        }
        return out
    }
}
