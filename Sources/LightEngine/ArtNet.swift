import Foundation

/// Art-Net 4 (protocol version 14) packet codec.
///
/// ArtDmx and ArtPoll are little-endian opcodes on UDP port 6454.
/// The 15-bit port-address is Net (7 bits) + Sub-Net (4) + Universe (4),
/// stored little-endian. Show universe 1 is port-address 0 when the
/// show offset is -1, which matches the usual ENTTEC node mapping.
public enum ArtNet {
    public static let port: UInt16 = 6454
    public static let protocolVersion: UInt16 = 14
    public static let opcodeDMX: UInt16 = 0x5000
    public static let opcodePoll: UInt16 = 0x2000
    public static let opcodePollReply: UInt16 = 0x2100

    public struct DMXPacket: Equatable {
        public var portAddress: Int
        public var sequence: UInt8
        public var physical: UInt8
        public var data: [UInt8]
    }

    public struct Node: Equatable {
        public var ip: String
        public var udpPort: Int
        public var shortName: String
        public var longName: String
        public var portCount: Int
    }

    public static func encodeDMX(portAddress: Int, sequence: UInt8, physical: UInt8 = 0, data: [UInt8]) -> Data {
        var payload = data
        if payload.count > 512 { payload = Array(payload.prefix(512)) }
        if payload.count < 2 { payload.append(contentsOf: repeatElement(0, count: 2 - payload.count)) }
        if payload.count % 2 != 0 { payload.append(0) }

        var packet = Data()
        packet.append(contentsOf: id)
        packet.appendLE16(opcodeDMX)
        packet.appendBE16(protocolVersion)
        packet.append(sequence)
        packet.append(physical)
        let address = UInt16(clamp(Double(portAddress), 0, 32767))
        packet.appendLE16(address)
        packet.appendBE16(UInt16(payload.count))
        packet.append(contentsOf: payload)
        return packet
    }

    public static func encodePoll(talkToMe: UInt8 = 0x02, priority: UInt8 = 0) -> Data {
        var packet = Data()
        packet.append(contentsOf: id)
        packet.appendLE16(opcodePoll)
        packet.appendBE16(protocolVersion)
        packet.append(talkToMe)
        packet.append(priority)
        return packet
    }

    public static func parseDMX(_ data: Data) -> DMXPacket? {
        guard data.count >= 18, matchesID(data) else { return nil }
        guard data.readLE16(8) == opcodeDMX else { return nil }
        let length = Int(data.readBE16(16))
        guard length >= 2, data.count >= 18 + length else { return nil }
        let portAddress = Int(data.readLE16(14) & 0x7FFF)
        let dmx = Array(data[18..<(18 + length)])
        return DMXPacket(portAddress: portAddress, sequence: data[12], physical: data[13], data: dmx)
    }

    public static func parsePollReply(_ data: Data) -> Node? {
        guard data.count >= 44, matchesID(data) else { return nil }
        guard data.readLE16(8) == opcodePollReply else { return nil }
        let ip = "\(data[10]).\(data[11]).\(data[12]).\(data[13])"
        let udp = Int(data.readLE16(14))
        let shortName = cString(data, 26, 18)
        let longName = data.count >= 108 ? cString(data, 44, 64) : ""
        let ports = data.count >= 174 ? Int(data.readBE16(172)) : 0
        return Node(ip: ip, udpPort: udp, shortName: shortName, longName: longName, portCount: ports)
    }

    static let id: [UInt8] = [0x41, 0x72, 0x74, 0x2D, 0x4E, 0x65, 0x74, 0x00]

    private static func matchesID(_ data: Data) -> Bool {
        data.count >= 8 && Array(data.prefix(8)) == id
    }
}

public final class ArtNetDiscovery {
    /// Broadcast an ArtPoll and collect ArtPollReply packets until `timeout` elapses.
    public static func poll(host: String = "255.255.255.255", timeout: TimeInterval = 2) throws -> [ArtNet.Node] {
        let socket = try UDPSocket()
        try socket.setReuseAddress()
        try socket.setBroadcast()
        if (try? socket.bind(port: ArtNet.port)) == nil {
            try socket.bind(port: 0)
        }
        try socket.send(ArtNet.encodePoll(), to: host, port: ArtNet.port)
        var nodes: [ArtNet.Node] = []
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            let remain = Int(deadline.timeIntervalSinceNow * 1000)
            if remain <= 0 { break }
            guard let data = try socket.receive(timeoutMs: remain), let node = ArtNet.parsePollReply(data) else {
                continue
            }
            if !nodes.contains(where: { $0.ip == node.ip && $0.shortName == node.shortName }) {
                nodes.append(node)
            }
        }
        socket.close()
        return nodes
    }
}
