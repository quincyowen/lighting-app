import Foundation

public enum SACNSync {
    public static func encode(cid: [UInt8], sequence: UInt8, syncAddress: Int) -> [UInt8] {
        var bytes = Array(repeating: UInt8(0), count: 49)
        
        // [0..1] = 0x00, 0x10
        bytes[0] = 0x00
        bytes[1] = 0x10
        
        // [2..3] = 0, 0
        bytes[2] = 0
        bytes[3] = 0
        
        // [4..15] = ASCII "ASC-E1.17" then three 0 bytes
        let asciiBytes = Array("ASC-E1.17".utf8)
        for i in 0..<asciiBytes.count {
            bytes[4 + i] = asciiBytes[i]
        }
        
        // [16..17] = 0x70, 0x21 (0x7000 | 33)
        bytes[16] = 0x70
        bytes[17] = 0x21
        
        // [18..21] = 0x00000008
        bytes[18] = 0x00
        bytes[19] = 0x00
        bytes[20] = 0x00
        bytes[21] = 0x08
        
        // [22..37] = cid: first 16 bytes, padded with 0 if shorter
        let cidCount = min(cid.count, 16)
        for i in 0..<cidCount {
            bytes[22 + i] = cid[i]
        }
        
        // [38..39] = 0x70, 0x0B (0x7000 | 11)
        bytes[38] = 0x70
        bytes[39] = 0x0B
        
        // [40..43] = 0x00000001
        bytes[40] = 0x00
        bytes[41] = 0x00
        bytes[42] = 0x00
        bytes[43] = 0x01
        
        // [44] = sequence
        bytes[44] = sequence
        
        // [45..46] = syncAddress as UInt16 (UInt16(truncatingIfNeeded:))
        let syncAddr16 = UInt16(syncAddress)
        bytes[45] = UInt8((syncAddr16 >> 8) & 0xFF)
        bytes[46] = UInt8(syncAddr16 & 0xFF)
        
        // [47..48] = 0
        bytes[47] = 0
        bytes[48] = 0
        
        return bytes
    }
    
    public static func decode(_ bytes: [UInt8]) -> (sequence: UInt8, syncAddress: Int)? {
        guard isSyncPacket(bytes) else {
            return nil
        }
        
        let sequence = bytes[44]
        let syncAddress = Int(bytes[45] << 8 | bytes[46])
        
        return (sequence: sequence, syncAddress: syncAddress)
    }
    
    public static func isSyncPacket(_ bytes: [UInt8]) -> Bool {
        guard bytes.count >= 49 else {
            return false
        }
        
        // Check "ASC-E1.17" at offset 4
        let asciiBytes = Array("ASC-E1.17".utf8)
        for i in 0..<asciiBytes.count {
            if bytes[4 + i] != asciiBytes[i] {
                return false
            }
        }
        
        // Check [18..21] == 0,0,0,8
        if bytes[18] != 0 || bytes[19] != 0 || bytes[20] != 0 || bytes[21] != 8 {
            return false
        }
        
        // Check [40..43] == 0,0,0,1
        if bytes[40] != 0 || bytes[41] != 0 || bytes[42] != 0 || bytes[43] != 1 {
            return false
        }
        
        return true
    }
}