import Foundation

public enum HexDump {
    public static func lines(_ bytes: [UInt8], perLine: Int = 16) -> [String] {
        let n = max(1, perLine)
        var result: [String] = []
        
        for (index, chunk) in bytes.chunked(into: n).enumerated() {
            let address = index * n + 1
            let hexString = chunk.map { String(format: "%02X", $0) }.joined(separator: " ")
            result.append(String(format: "%03d: %@", address, hexString))
        }
        
        return result
    }
}
