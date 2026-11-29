import Foundation

public enum SLIPCodec {
    public static let end: UInt8 = 0xC0
    public static let esc: UInt8 = 0xDB
    public static let escEnd: UInt8 = 0xDC
    public static let escEsc: UInt8 = 0xDD
    
    public static func encode(_ packet: [UInt8]) -> [UInt8] {
        var result: [UInt8] = [end]
        
        for byte in packet {
            switch byte {
            case end:
                result.append(esc)
                result.append(escEnd)
            case esc:
                result.append(esc)
                result.append(escEsc)
            default:
                result.append(byte)
            }
        }
        
        result.append(end)
        return result
    }
    
    public struct Decoder {
        private var buffer: [UInt8] = []
        private var escaping = false
        private var packets: [[UInt8]] = []
        
        public init() {}
        
        /// Feed bytes as they arrive; returns each complete packet in order.
        public mutating func feed(_ bytes: [UInt8]) -> [[UInt8]] {
            packets.removeAll()
            
            for byte in bytes {
                if escaping {
                    switch byte {
                    case escEnd:
                        buffer.append(end)
                    case escEsc:
                        buffer.append(esc)
                    default:
                        buffer.append(byte)
                    }
                    escaping = false
                } else if byte == end {
                    if !buffer.isEmpty {
                        packets.append(buffer)
                        buffer = []
                    }
                } else if byte == esc {
                    escaping = true
                } else {
                    buffer.append(byte)
                }
            }
            
            return packets
        }
    }
}