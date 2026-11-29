import Foundation

public enum WebSocketFrame {
    public struct Frame: Equatable {
        public var fin: Bool
        public var opcode: UInt8
        public var payload: [UInt8]
        public init(fin: Bool, opcode: UInt8, payload: [UInt8]) {
            self.fin = fin
            self.opcode = opcode
            self.payload = payload
        }
    }
    public static let text: UInt8 = 0x1
    public static let binary: UInt8 = 0x2
    public static let close: UInt8 = 0x8
    public static let ping: UInt8 = 0x9
    public static let pong: UInt8 = 0xA
    /// Server-to-client frame: never masked.
    public static func encode(opcode: UInt8, payload: [UInt8], fin: Bool = true) -> [UInt8] {
        var result: [UInt8] = []
        
        // First byte: FIN bit + opcode
        let firstByte = (fin ? 0x80 : 0) | (opcode & 0x0F)
        result.append(firstByte)
        
        // Second byte: length indicator + payload length
        let length = payload.count
        if length < 126 {
            result.append(UInt8(length))
        } else if length <= 65535 {
            result.append(126)
            // Add 2-byte big-endian length
            result.append(UInt8((length >> 8) & 0xFF))
            result.append(UInt8(length & 0xFF))
        } else {
            result.append(127)
            // Add 8-byte big-endian length
            result.append(UInt8((length >> 56) & 0xFF))
            result.append(UInt8((length >> 48) & 0xFF))
            result.append(UInt8((length >> 40) & 0xFF))
            result.append(UInt8((length >> 32) & 0xFF))
            result.append(UInt8((length >> 24) & 0xFF))
            result.append(UInt8((length >> 16) & 0xFF))
            result.append(UInt8((length >> 8) & 0xFF))
            result.append(UInt8(length & 0xFF))
        }
        
        // Add payload
        result += payload
        
        return result
    }
    
    /// Decodes one frame from the start of bytes. nil when more bytes are needed.
    public static func decode(_ bytes: [UInt8]) -> (frame: Frame, consumed: Int)? {
        // Need at least 2 bytes for header
        if bytes.count < 2 {
            return nil
        }
        
        let byte0 = bytes[0]
        let byte1 = bytes[1]
        
        // Parse header
        let fin = (byte0 & 0x80) != 0
        let opcode = byte0 & 0x0F
        let masked = (byte1 & 0x80) != 0
        let len7 = byte1 & 0x7F
        
        // Calculate payload length
        var payloadLength: Int
        var headerSize = 2
        
        if len7 == 126 {
            // Next 2 bytes are the length
            if bytes.count < 4 {
                return nil
            }
            payloadLength = (Int(bytes[2]) << 8) + Int(bytes[3])
            headerSize = 4
        } else if len7 == 127 {
            // Next 8 bytes are the length
            if bytes.count < 10 {
                return nil
            }
            payloadLength = (Int(bytes[2]) << 56) + (Int(bytes[3]) << 48) + (Int(bytes[4]) << 40) + (Int(bytes[5]) << 32) +
                           (Int(bytes[6]) << 24) + (Int(bytes[7]) << 16) + (Int(bytes[8]) << 8) + Int(bytes[9])
            headerSize = 10
        } else {
            payloadLength = Int(len7)
        }
        
        // If masked, we need the 4-byte mask key
        if masked {
            if bytes.count < headerSize + 4 {
                return nil
            }
            let key = [bytes[headerSize], bytes[headerSize + 1], bytes[headerSize + 2], bytes[headerSize + 3]]
            headerSize += 4
            
            // Check if we have enough bytes for the payload
            if bytes.count < headerSize + payloadLength {
                return nil
            }
            
            // Decode the payload with the mask key
            var payload: [UInt8] = []
            for i in 0..<payloadLength {
                payload.append(bytes[headerSize + i] ^ key[i % 4])
            }
            
            return (Frame(fin: fin, opcode: opcode, payload: payload), headerSize + payloadLength)
        } else {
            // Unmasked frame - check if we have enough bytes for the payload
            if bytes.count < headerSize + payloadLength {
                return nil
            }
            
            let payload = Array(bytes[headerSize..<(headerSize + payloadLength)])
            return (Frame(fin: fin, opcode: opcode, payload: payload), headerSize + payloadLength)
        }
    }
}