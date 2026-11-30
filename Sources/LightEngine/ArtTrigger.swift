import Foundation

public enum ArtTrigger {
    public static func packet(oem: Int, key: Int, subKey: Int) -> [UInt8] {
        var result = [UInt8](repeating: 0, count: 530)
        
        // "Art-Net\0" (8 bytes)
        let artNet = "Art-Net\0"
        for (index, char) in artNet.enumerated() {
            result[index] = UInt8(char.asciiValue!)
        }
        
        // OpCode 0x9900 little-endian (0x00, 0x99)
        result[8] = 0x00
        result[9] = 0x99
        
        // ProtVerHi 0, ProtVerLo 14
        result[10] = 0
        result[11] = 14
        
        // Filler 0, Filler 0
        result[12] = 0
        result[13] = 0
        
        // OemHi, OemLo (oem & 0xFFFF)
        let oemHi = (oem >> 8) & 0xFF
        let oemLo = oem & 0xFF
        result[14] = UInt8(oemHi)
        result[15] = UInt8(oemLo)
        
        // Key, SubKey (key & 0xFF, subKey & 0xFF)
        result[16] = UInt8(key & 0xFF)
        result[17] = UInt8(subKey & 0xFF)
        
        return result
    }
    
    /// [oem, key, subKey]
    public static func parse(_ bytes: [UInt8]) -> [Int]? {
        // Check if count >= 18 and first 8 bytes are "Art-Net\0"
        guard bytes.count >= 18 else { return nil }
        let artNet = "Art-Net\0"
        for (index, char) in artNet.enumerated() {
            if bytes[index] != UInt8(char.asciiValue!) {
                return nil
            }
        }
        
        // Check bytes 8 and 9 are 0x00, 0x99
        guard bytes[8] == 0x00 && bytes[9] == 0x99 else { return nil }
        
        // Return [OemHi << 8 | OemLo, Key, SubKey] from bytes 14...17
        let oem = (Int(bytes[14]) << 8) | Int(bytes[15])
        let key = Int(bytes[16])
        let subKey = Int(bytes[17])
        
        return [oem, key, subKey]
    }
    
    public static func keyName(_ key: Int) -> String {
        switch key {
        case 0: return "ascii"
        case 1: return "macro"
        case 2: return "soft"
        case 3: return "show"
        default: return "undefined"
        }
    }
}