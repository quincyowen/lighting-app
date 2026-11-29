import Foundation

public enum OSCStreamFramer {
    public static func frame(_ packet: [UInt8]) -> [UInt8] {
        let length = UInt32(packet.count)
        let lengthBytes = [
            UInt8((length >> 24) & 0xFF),
            UInt8((length >> 16) & 0xFF),
            UInt8((length >> 8) & 0xFF),
            UInt8(length & 0xFF)
        ]
        return lengthBytes + packet
    }
    
    public struct Reader {
        public private(set) var broken: Bool
        private var buffer: [UInt8]
        private let maxPacket: Int
        
        public init(maxPacket: Int = 65536) {
            self.broken = false
            self.buffer = []
            self.maxPacket = maxPacket
        }
        
        public mutating func feed(_ bytes: [UInt8]) -> [[UInt8]] {
            if broken {
                return []
            }
            
            buffer.append(contentsOf: bytes)
            var result: [[UInt8]] = []
            
            while buffer.count >= 4 {
                let size = (UInt32(buffer[0]) << 24) |
                           (UInt32(buffer[1]) << 16) |
                           (UInt32(buffer[2]) << 8) |
                           UInt32(buffer[3])
                
                if size > UInt32(maxPacket) {
                    broken = true
                    buffer.removeAll()
                    return result
                }
                
                let totalSize = 4 + Int(size)
                if buffer.count < totalSize {
                    break
                }
                
                let packet = Array(buffer[4..<totalSize])
                if size > 0 {
                    result.append(packet)
                }
                
                buffer.removeFirst(totalSize)
            }
            
            return result
        }
    }
}