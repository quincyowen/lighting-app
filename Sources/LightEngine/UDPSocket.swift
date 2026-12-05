import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// A small UDP socket used by Art-Net and sACN. POSIX only, so the same code
/// builds on Linux and macOS without Network.framework.
final class UDPSocket {
    private var fd: Int32

    init() throws {
        #if canImport(Darwin)
        fd = socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP)
        #else
        fd = socket(AF_INET, Int32(SOCK_DGRAM.rawValue), Int32(IPPROTO_UDP))
        #endif
        if fd < 0 {
            throw LightError("Could not open UDP socket: \(Self.lastError())")
        }
    }

    /// A send to a missing node returns at once instead of stalling the frame clock.
    func setNonBlocking() {
        let flags = fcntl(fd, F_GETFL, 0)
        if flags < 0 { return }
        _ = fcntl(fd, F_SETFL, flags | O_NONBLOCK)
    }

    func setReuseAddress() throws {
        try setInt(SOL_SOCKET, SO_REUSEADDR, 1)
    }

    func setBroadcast() throws {
        try setInt(SOL_SOCKET, SO_BROADCAST, 1)
    }

    func setMulticastTTL(_ ttl: Int) throws {
        #if canImport(Darwin)
        var value = UInt8(clamp(Double(ttl), 0, 255))
        let result = setsockopt(fd, Int32(IPPROTO_IP), Int32(IP_MULTICAST_TTL), &value, socklen_t(MemoryLayout<UInt8>.size))
        #else
        var value = Int32(ttl)
        let result = setsockopt(fd, Int32(IPPROTO_IP), Int32(IP_MULTICAST_TTL), &value, socklen_t(MemoryLayout<Int32>.size))
        #endif
        if result != 0 {
            throw LightError("Could not set multicast TTL: \(Self.lastError())")
        }
    }

    func bind(port: UInt16) throws {
        var address = sockaddr_in()
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = port.bigEndian
        #if canImport(Darwin)
        address.sin_addr.s_addr = in_addr_t(INADDR_ANY)
        #else
        address.sin_addr.s_addr = in_addr_t(0)
        #endif
        let result = withUnsafePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { rebound in
                systemBind(fd, rebound, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        if result != 0 {
            throw LightError("Could not bind UDP port \(port): \(Self.lastError())")
        }
    }

    func send(_ data: Data, to host: String, port: UInt16) throws {
        var address = sockaddr_in()
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = port.bigEndian
        let parsed = host.withCString { inet_pton(AF_INET, $0, &address.sin_addr) }
        if parsed != 1 {
            throw LightError("\(host) is not an IPv4 address")
        }
        let sent: Int = data.withUnsafeBytes { buffer in
            guard let base = buffer.baseAddress else { return 0 }
            return withUnsafePointer(to: &address) { pointer in
                pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { rebound in
                    systemSend(fd, base, buffer.count, 0, rebound, socklen_t(MemoryLayout<sockaddr_in>.size))
                }
            }
        }
        if sent < 0 {
            throw LightError("UDP send to \(host):\(port) failed: \(Self.lastError())")
        }
    }

    func receive(timeoutMs: Int) throws -> Data? {
        var pollItem = pollfd(fd: fd, events: Int16(POLLIN), revents: 0)
        let waited = poll(&pollItem, 1, Int32(timeoutMs))
        if waited == 0 { return nil }
        if waited < 0 {
            if errno == EINTR { return nil }
            throw LightError("UDP poll failed: \(Self.lastError())")
        }
        var buffer = [UInt8](repeating: 0, count: 2048)
        let count = systemRecv(fd, &buffer, buffer.count, 0)
        if count < 0 {
            throw LightError("UDP receive failed: \(Self.lastError())")
        }
        if count == 0 { return nil }
        return Data(buffer.prefix(count))
    }

    func close() {
        if fd >= 0 {
            _ = systemClose(fd)
            fd = -1
        }
    }

    deinit { close() }

    private func setInt(_ level: Int32, _ option: Int32, _ value: Int32) throws {
        var stored = value
        let result = setsockopt(fd, level, option, &stored, socklen_t(MemoryLayout<Int32>.size))
        if result != 0 {
            throw LightError("setsockopt failed: \(Self.lastError())")
        }
    }

    private static func lastError() -> String {
        String(cString: strerror(errno))
    }
}

private func systemBind(_ fd: Int32, _ address: UnsafePointer<sockaddr>, _ length: socklen_t) -> Int32 {
    bind(fd, address, length)
}

private func systemSend(
    _ fd: Int32,
    _ buffer: UnsafeRawPointer,
    _ length: Int,
    _ flags: Int32,
    _ address: UnsafePointer<sockaddr>,
    _ addressLength: socklen_t
) -> Int {
    sendto(fd, buffer, length, flags, address, addressLength)
}

private func systemRecv(_ fd: Int32, _ buffer: UnsafeMutableRawPointer, _ length: Int, _ flags: Int32) -> Int {
    recv(fd, buffer, length, flags)
}

private func systemClose(_ fd: Int32) -> Int32 {
    close(fd)
}
