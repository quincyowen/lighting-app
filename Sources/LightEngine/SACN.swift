import Foundation

/// ANSI E1.31 (sACN) data-packet codec.
///
/// A full universe is 638 bytes: 126 bytes of root, framing, and DMP header
/// plus a null start code and 512 slots. Multicast address for universe N is
/// 239.255.(N >> 8).(N & 0xFF). Priority is the wire priority (0...200, default
/// 100), which receivers use to pick a source. It is not the playback priority.
public enum SACN {
    public static let port: UInt16 = 5568
    public static let packetLength = 638
    public static let defaultPriority: UInt8 = 100

    public struct DataPacket: Equatable {
        public var cid: [UInt8]
        public var sourceName: String
        public var priority: UInt8
        public var sequence: UInt8
        public var options: UInt8
        public var universe: Int
        public var startCode: UInt8
        public var slots: [UInt8]
    }

    public static func multicastAddress(universe: Int) -> String {
        let value = UInt16(clamp(Double(universe), 1, 63999))
        return "239.255.\(value >> 8).\(value & 0xFF)"
    }

    public static func encode(
        universe: Int,
        slots: [UInt8],
        sequence: UInt8,
        priority: UInt8 = defaultPriority,
        sourceName: String = "LightEngine",
        cid: [UInt8],
        options: UInt8 = 0,
        syncAddress: UInt16 = 0,
        startCode: UInt8 = 0
    ) -> Data {
        var dmx = slots
        if dmx.count > 512 { dmx = Array(dmx.prefix(512)) }
        if dmx.count < 512 { dmx.append(contentsOf: repeatElement(0, count: 512 - dmx.count)) }

        // Layout (E1.31 data packet, 512 slots):
        //  0  preamble size 0x0010, post-amble 0x0000, ACN id "ASC-E1.17"
        // 16  root flags/length, vector 0x00000004, CID
        // 38  framing flags/length, vector 0x00000002, source name, priority, sync, sequence, options, universe
        // 115 DMP flags/length, vector 0x02, type 0xA1, address 0, increment 1, count 513, start code
        // 126 slots
        let total = 638
        var packet = Data(count: total)
        packet[0] = 0x00
        packet[1] = 0x10
        packet[2] = 0x00
        packet[3] = 0x00
        let ident: [UInt8] = [0x41, 0x53, 0x43, 0x2D, 0x45, 0x31, 0x2E, 0x31, 0x37, 0x00, 0x00, 0x00]
        packet.replace(at: 4, ident)

        writeFlagsLength(&packet, at: 16, pduLength: total - 16)
        packet.writeBE32(0x0000_0004, at: 18)
        var identity = cid
        if identity.count < 16 { identity.append(contentsOf: repeatElement(0, count: 16 - identity.count)) }
        packet.replace(at: 22, Array(identity.prefix(16)))

        writeFlagsLength(&packet, at: 38, pduLength: total - 38)
        packet.writeBE32(0x0000_0002, at: 40)
        packet.replace(at: 44, sourceNameBytes(sourceName))
        packet[108] = min(priority, 200)
        packet.writeBE16(syncAddress, at: 109)
        packet[111] = sequence
        packet[112] = options
        packet.writeBE16(UInt16(clamp(Double(universe), 1, 63999)), at: 113)

        writeFlagsLength(&packet, at: 115, pduLength: total - 115)
        packet[117] = 0x02
        packet[118] = 0xA1
        packet.writeBE16(0x0000, at: 119)
        packet.writeBE16(0x0001, at: 121)
        packet.writeBE16(513, at: 123)
        packet[125] = startCode
        packet.replace(at: 126, dmx)
        return packet
    }

    public static func parse(_ data: Data) -> DataPacket? {
        guard data.count >= 126 else { return nil }
        guard data[0] == 0x00, data[1] == 0x10, data[4] == 0x41, data[5] == 0x53 else { return nil }
        guard data.readBE32(18) == 0x0000_0004 else { return nil }
        guard data.readBE32(40) == 0x0000_0002 else { return nil }
        let cid = Array(data[22..<38])
        let name = cString(data, 44, 64)
        let priority = data[108]
        let sequence = data[111]
        let options = data[112]
        let universe = Int(data.readBE16(113))
        let count = Int(data.readBE16(123))
        guard count >= 1, data.count >= 126 + (count - 1) else { return nil }
        let start = data[125]
        let slots = Array(data[126..<(126 + count - 1)])
        return DataPacket(
            cid: cid,
            sourceName: name,
            priority: priority,
            sequence: sequence,
            options: options,
            universe: universe,
            startCode: start,
            slots: slots
        )
    }

    private static func writeFlagsLength(_ packet: inout Data, at offset: Int, pduLength: Int) {
        let value = UInt16(0x7000 | (pduLength & 0x0FFF))
        packet.writeBE16(value, at: offset)
    }

    private static func sourceNameBytes(_ name: String) -> [UInt8] {
        var bytes = Array(name.utf8.prefix(63))
        bytes.append(0)
        if bytes.count < 64 {
            bytes.append(contentsOf: repeatElement(0, count: 64 - bytes.count))
        }
        return Array(bytes.prefix(64))
    }
}
