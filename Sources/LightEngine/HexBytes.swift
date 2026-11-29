import Foundation

public enum HexBytes {
    public static func parse(_ text: String) -> [UInt8]? {
        let tokens = text.split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\n" || $0 == "\r" || $0 == "," }).filter { !$0.isEmpty }
        var bytes: [UInt8] = []
        
        for token in tokens {
            var hexString = String(token)
            if hexString.hasPrefix("0x") || hexString.hasPrefix("0X") {
                hexString.removeFirst(2)
            }
            
            if hexString.count % 2 != 0 || hexString.isEmpty || !hexString.allSatisfy({ "0123456789abcdefABCDEF".contains($0) }) {
                return nil
            }
            
            for i in stride(from: 0, to: hexString.count, by: 2) {
                let startIndex = hexString.index(hexString.startIndex, offsetBy: i)
                let endIndex = hexString.index(startIndex, offsetBy: 2)
                let byteString = String(hexString[startIndex..<endIndex])
                if let byte = UInt8(byteString, radix: 16) {
                    bytes.append(byte)
                } else {
                    return nil
                }
            }
        }
        
        return bytes
    }
    
    public static func format(_ bytes: [UInt8]) -> String {
        return bytes.map { String(format: "%02X", $0) }.joined(separator: " ")
    }
}
