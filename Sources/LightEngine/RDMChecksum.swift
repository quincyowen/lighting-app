import Foundation

public enum RDMChecksum {
    /// [high byte, low byte]
    public static func checksum(_ bytes: [UInt8]) -> [UInt8] {
        let sum = bytes.reduce(0) { $0 + Int($1) } & 0xFFFF
        return [UInt8(sum >> 8), UInt8(sum & 0xFF)]
    }
    
    public static func verify(_ packet: [UInt8]) -> Bool {
        guard packet.count >= 3 else {
            return false
        }
        let checksumBytes = [packet[packet.count - 2], packet[packet.count - 1]]
        let computedChecksum = checksum(Array(packet.dropLast(2)))
        return checksumBytes == computedChecksum
    }
}
