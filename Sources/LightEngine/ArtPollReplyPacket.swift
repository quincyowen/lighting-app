import Foundation

public enum ArtPollReplyPacket {
    private static func put(_ p: inout [UInt8], _ s: String, at: Int, max: Int) {
        var i = 0
        for ch in s {
            if i == max { break }
            p[at + i] = ch.asciiValue ?? 0x3F
            i += 1
        }
    }
    public static func packet(ip: [UInt8], mac: [UInt8], shortName: String, longName: String, nodeReport: String, numPorts: Int) -> [UInt8]? {
        guard ip.count == 4, mac.count == 6 else { return nil }
        var p = [UInt8](repeating: 0, count: 239)
        let id: [UInt8] = Array("Art-Net".utf8) + [0]
        for i in 0..<8 { p[i] = id[i] }
        p[8] = 0x00; p[9] = 0x21
        for i in 0..<4 { p[10 + i] = ip[i]; p[207 + i] = ip[i] }
        p[14] = 0x36; p[15] = 0x19
        p[20] = 0x00; p[21] = 0xFF
        put(&p, shortName, at: 26, max: 17)
        put(&p, longName, at: 44, max: 63)
        put(&p, nodeReport, at: 108, max: 63)
        p[172] = 0; p[173] = UInt8(min(4, max(0, numPorts)))
        p[200] = 0x01
        for i in 0..<6 { p[201 + i] = mac[i] }
        p[211] = 1
        p[212] = 0x08
        return p
    }
}
