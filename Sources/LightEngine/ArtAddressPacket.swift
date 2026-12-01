import Foundation

public enum ArtAddressPacket {
    private static func ascii(_ s: String, max: Int) -> [UInt8] {
        var out: [UInt8] = []
        for ch in s {
            if out.count == max { break }
            if let a = ch.asciiValue { out.append(a) } else { out.append(0x3F) }
        }
        return out
    }
    public static func packet(net: Int?, subnet: Int?, swOut: [Int?], shortName: String, longName: String, command: UInt8) -> [UInt8] {
        var p = [UInt8](repeating: 0, count: 107)
        let id: [UInt8] = Array("Art-Net".utf8) + [0]
        for i in 0..<8 { p[i] = id[i] }
        p[8] = 0x00; p[9] = 0x60; p[10] = 0; p[11] = 14
        p[12] = net.map { 0x80 | UInt8($0 & 0x7F) } ?? 0x7F
        p[13] = 0
        for (i, b) in ascii(shortName, max: 17).enumerated() { p[14 + i] = b }
        for (i, b) in ascii(longName, max: 63).enumerated() { p[32 + i] = b }
        for k in 0..<4 { p[96 + k] = 0x7F }
        for k in 0..<4 {
            if k < swOut.count, let v = swOut[k] { p[100 + k] = 0x80 | UInt8(v & 0x0F) } else { p[100 + k] = 0x7F }
        }
        p[104] = subnet.map { 0x80 | UInt8($0 & 0x0F) } ?? 0x7F
        p[105] = 0xFF
        p[106] = command
        return p
    }
}
