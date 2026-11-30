import Foundation

public enum KiNetPacket {
    public static func packet(dmx: [UInt8], sequence: UInt32) -> [UInt8] {
        // Header fields
        let magic: [UInt8] = [0x4A, 0xDC, 0x01, 0x04]
        let version: [UInt8] = [0x01, 0x00]
        let type: [UInt8] = [0x01, 0x01]
        let sequenceBytes = sequence.littleEndianBytes
        let port: [UInt8] = [0x00]
        let flags: [UInt8] = [0x00]
        let timer: [UInt8] = [0x00, 0x00]
        let universe: [UInt8] = [0xFF, 0xFF, 0xFF, 0xFF]
        let startCode: [UInt8] = [0x00]
        
        // DMX data (max 512 bytes)
        let dmxData = dmx.count > 512 ? Array(dmx[0..<512]) : dmx
        
        // Combine all parts
        var result = magic + version + type + sequenceBytes + port + flags + timer + universe + startCode
        result += dmxData
        
        return result
    }
    
    /// The DMX slots after the start code, or nil when it is not a KiNET v1 DMXOUT packet.
    public static func parse(_ bytes: [UInt8]) -> [UInt8]? {
        // Check if we have enough bytes for header
        guard bytes.count >= 21 else {
            return nil
        }
        
        // Check magic number and version/type fields
        let expectedHeader = [0x4A, 0xDC, 0x01, 0x04, 0x01, 0x00, 0x01, 0x01]
        for (index, value) in expectedHeader.enumerated() {
            if bytes[index] != value {
                return nil
            }
        }
        
        // Check start code is 0x00
        if bytes[20] != 0x00 {
            return nil
        }
        
        // Return DMX data (from index 21 to end)
        return Array(bytes[21...])
    }
}

extension UInt32 {
    var littleEndianBytes: [UInt8] {
        let value = self.littleEndian
        return [
            UInt8((value >> 0) & 0xFF),
            UInt8((value >> 8) & 0xFF),
            UInt8((value >> 16) & 0xFF),
            UInt8((value >> 24) & 0xFF)
        ]
    }
}