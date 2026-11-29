import Foundation

public enum HexDump {
    public static func lines(_ bytes: [UInt8], perLine: Int = 16) -> [String] {
        let n = max(1, perLine)
        var result: [String] = []
        
        for start in stride(from: 0, to: bytes.count, by: n) {
            let chunk = bytes[start..<min(start + n, bytes.count)]
            let address = String(format: "%03d", start + 1)
            let hexString = chunk.map { String(format: "%02X", $0) }.joined(separator: " ")
            result.append(address + ": " + hexString)
        }

        return result
    }
}
