import Foundation

public enum ArtCommandPacket {
    private static let id: [UInt8] = Array("Art-Net".utf8) + [0]
    public static func packet(esta: UInt16, commands: [[String]]) -> [UInt8]? {
        var text = ""
        for c in commands where c.count == 2 { text += c[0] + "=" + c[1] + "&" }
        let bytes = Array(text.utf8) + [0]
        guard bytes.count <= 512 else { return nil }
        return id + [0x00, 0x24, 0, 14, UInt8(esta >> 8), UInt8(esta & 0xFF), UInt8(bytes.count >> 8), UInt8(bytes.count & 0xFF)] + bytes
    }
    public static func parse(_ packet: [UInt8]) -> [[String]]? {
        guard packet.count >= 16, Array(packet[0..<8]) == id, packet[8] == 0x00, packet[9] == 0x24 else { return nil }
        let len = Int(packet[14]) << 8 | Int(packet[15])
        let end = min(packet.count, 16 + len)
        var data: [UInt8] = []
        for b in packet[16..<end] { if b == 0 { break }; data.append(b) }
        guard let text = String(bytes: data, encoding: .utf8) else { return nil }
        var out: [[String]] = []
        for piece in text.split(separator: "&") {
            guard let eq = piece.firstIndex(of: "=") else { continue }
            out.append([String(piece[..<eq]), String(piece[piece.index(after: eq)...])])
        }
        return out
    }
}
