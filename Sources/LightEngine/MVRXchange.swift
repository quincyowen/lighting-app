import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

/// MVR-xchange (DIN SPEC 15801). TCP packets use the spec's field order, big-endian.
/// WebSocket mode sends the same JSON as a text frame, without this header.
/// Discovery is mDNS service `_mvrxchange._tcp` with a group subname. This station
/// speaks the protocol on 127.0.0.1 so a test can exchange a scene without advertising on the network.
public enum MVRXchange {
    public static let header: UInt32 = 778682
    public static let version: UInt32 = 1
    public static let serviceType = "_mvrxchange._tcp"

    public static func jsonPacket(_ json: String, number: UInt32 = 0, count: UInt32 = 1) -> Data {
        packet(Data(json.utf8), type: 0, number: number, count: count)
    }

    public static func filePacket(_ file: Data, number: UInt32 = 0, count: UInt32 = 1) -> Data {
        packet(file, type: 1, number: number, count: count)
    }

    public static func packet(_ payload: Data, type: UInt32, number: UInt32, count: UInt32) -> Data {
        var data = Data()
        data.appendBE(header)
        data.appendBE(version)
        data.appendBE(number)
        data.appendBE(count)
        data.appendBE(type)
        data.appendBE(UInt64(payload.count))
        data.append(payload)
        return data
    }

    public static func parse(_ data: Data) throws -> (type: UInt32, number: UInt32, count: UInt32, payload: Data) {
        guard data.count >= 28 else { throw LightError("MVR-xchange packet is short") }
        let bytes = [UInt8](data)
        let magic = UInt32(bytes[0]) << 24 | UInt32(bytes[1]) << 16 | UInt32(bytes[2]) << 8 | UInt32(bytes[3])
        guard magic == header else { throw LightError("MVR-xchange header is \(magic)") }
        let number = UInt32(bytes[8]) << 24 | UInt32(bytes[9]) << 16 | UInt32(bytes[10]) << 8 | UInt32(bytes[11])
        let count = UInt32(bytes[12]) << 24 | UInt32(bytes[13]) << 16 | UInt32(bytes[14]) << 8 | UInt32(bytes[15])
        let type = UInt32(bytes[16]) << 24 | UInt32(bytes[17]) << 16 | UInt32(bytes[18]) << 8 | UInt32(bytes[19])
        var length: UInt64 = 0
        for byte in bytes[20..<28] { length = (length << 8) | UInt64(byte) }
        let start = 28
        guard data.count >= start + Int(length) else { throw LightError("MVR-xchange payload is short") }
        return (type, number, count, data.subdata(in: start..<(start + Int(length))))
    }

    public static func join(stationName: String, stationUUID: String, fileUUID: String, fileSize: Int) -> String {
        """
        {"Type":"MVR_JOIN","StationName":"\(stationName)","StationUUID":"\(stationUUID)","Commits":[{"Type":"MVR_COMMIT","verMajor":1,"verMinor":6,"FileUUID":"\(fileUUID)","FileSize":\(fileSize),"StationUUID":"\(stationUUID)"}]}
        """
    }

    public static func joinReply(stationUUID: String, fileUUID: String, fileSize: Int) -> String {
        """
        {"Type":"MVR_JOIN_RET","OK":true,"StationUUID":"\(stationUUID)","Commits":[{"FileUUID":"\(fileUUID)","FileSize":\(fileSize)}]}
        """
    }

    public static func request(fileUUID: String, from stationUUID: String) -> String {
        #"{"Type":"MVR_REQUEST","FileUUID":"\#(fileUUID)","FromStationUUID":"\#(stationUUID)"}"#
    }

    /// One station holds an MVR file. A peer on localhost joins, requests it, and receives the bytes.
    public static func exchangeOnLocalhost(file: Data, fileUUID: String) throws -> Data {
        let listener = try listenLocalhost()
        defer { close(listener.fd) }
        #if canImport(Darwin)
        let peer = socket(AF_INET, SOCK_STREAM, 0)
        #else
        let peer = socket(AF_INET, Int32(SOCK_STREAM.rawValue), 0)
        #endif
        guard peer >= 0 else { throw LightError("MVR-xchange could not open a peer socket") }
        defer { close(peer) }
        var peerAddress = sockaddr_in()
        peerAddress.sin_family = sa_family_t(AF_INET)
        peerAddress.sin_port = in_port_t(listener.port).bigEndian
        peerAddress.sin_addr = in_addr(s_addr: inet_addr("127.0.0.1"))
        let connected = withUnsafePointer(to: &peerAddress) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { connect(peer, $0, socklen_t(MemoryLayout<sockaddr_in>.size)) }
        }
        guard connected == 0 else { throw LightError("MVR-xchange could not connect to localhost") }
        let client = accept(listener.fd, nil, nil)
        guard client >= 0 else { throw LightError("MVR-xchange accept failed") }
        defer { close(client) }
        try writeAll(peer, jsonPacket(join(stationName: "Lighting", stationUUID: "station-a", fileUUID: fileUUID, fileSize: file.count)))
        _ = try readPacket(client)
        try writeAll(client, jsonPacket(joinReply(stationUUID: "station-b", fileUUID: fileUUID, fileSize: file.count)))
        _ = try readPacket(peer)
        try writeAll(peer, jsonPacket(request(fileUUID: fileUUID, from: "station-b")))
        let requestPacket = try readPacket(client)
        guard requestPacket.type == 0 else { throw LightError("expected a request") }
        try writeAll(client, filePacket(file))
        let received = try readPacket(peer)
        guard received.type == 1 else { throw LightError("MVR-xchange file packet missing") }
        return received.payload
    }

    private static func listenLocalhost() throws -> (fd: Int32, port: Int) {
        #if canImport(Darwin)
        let listener = socket(AF_INET, SOCK_STREAM, 0)
        #else
        let listener = socket(AF_INET, Int32(SOCK_STREAM.rawValue), 0)
        #endif
        guard listener >= 0 else { throw LightError("MVR-xchange could not open a socket") }
        var address = sockaddr_in()
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = 0
        address.sin_addr = in_addr(s_addr: inet_addr("127.0.0.1"))
        let bound = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { bind(listener, $0, socklen_t(MemoryLayout<sockaddr_in>.size)) }
        }
        guard bound == 0, listen(listener, 1) == 0 else {
            close(listener)
            throw LightError("MVR-xchange could not listen on localhost")
        }
        var boundAddress = sockaddr_in()
        var length = socklen_t(MemoryLayout<sockaddr_in>.size)
        _ = withUnsafeMutablePointer(to: &boundAddress) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { getsockname(listener, $0, &length) }
        }
        return (listener, Int(UInt16(bigEndian: boundAddress.sin_port)))
    }

    private static func readPacket(_ fd: Int32) throws -> (type: UInt32, payload: Data) {
        let header = try readCount(fd, 28)
        let payload = try readCount(fd, payloadLength(header))
        var whole = header
        whole.append(payload)
        let message = try parse(whole)
        return (message.type, message.payload)
    }

    private static func payloadLength(_ header: Data) -> Int {
        let bytes = [UInt8](header)
        var length: UInt64 = 0
        for byte in bytes[20..<28] { length = (length << 8) | UInt64(byte) }
        return Int(length)
    }

    private static func readCount(_ fd: Int32, _ count: Int) throws -> Data {
        var data = Data()
        while data.count < count {
            var buffer = [UInt8](repeating: 0, count: count - data.count)
            let readCount = read(fd, &buffer, buffer.count)
            if readCount <= 0 { throw LightError("MVR-xchange connection closed") }
            data.append(buffer, count: readCount)
        }
        return data
    }

    private static func writeAll(_ fd: Int32, _ data: Data) throws {
        try data.withUnsafeBytes { raw in
            guard let base = raw.baseAddress else { return }
            var sent = 0
            while sent < data.count {
                let wrote = write(fd, base.advanced(by: sent), data.count - sent)
                if wrote <= 0 { throw LightError("MVR-xchange write failed") }
                sent += wrote
            }
        }
    }
}

private extension Data {
    mutating func appendBE(_ value: UInt32) {
        append(UInt8((value >> 24) & 0xff))
        append(UInt8((value >> 16) & 0xff))
        append(UInt8((value >> 8) & 0xff))
        append(UInt8(value & 0xff))
    }

    mutating func appendBE(_ value: UInt64) {
        for shift in stride(from: 56, through: 0, by: -8) {
            append(UInt8((value >> shift) & 0xff))
        }
    }
}
