import Foundation

public enum EnttecPro {
    public static func frame(label: UInt8, data: [UInt8]) -> [UInt8]? {
        guard data.count <= 600 else { return nil }
        return [0x7E, label, UInt8(data.count & 0xFF), UInt8(data.count >> 8)] + data + [0xE7]
    }
    public static func sendDMX(_ slots: [UInt8]) -> [UInt8] {
        var s = Array(slots.prefix(512))
        while s.count < 24 { s.append(0) }
        return frame(label: 6, data: [0x00] + s)!
    }
    public static func parse(_ buffer: inout [UInt8]) -> [[UInt8]] {
        var out: [[UInt8]] = []
        while true {
            while let f = buffer.first, f != 0x7E { buffer.removeFirst() }
            guard buffer.count >= 4 else { break }
            let len = Int(buffer[2]) | Int(buffer[3]) << 8
            if len > 600 { buffer.removeFirst(); continue }
            guard buffer.count >= 5 + len else { break }
            if buffer[4 + len] != 0xE7 { buffer.removeFirst(); continue }
            out.append([buffer[1]] + Array(buffer[4..<(4 + len)]))
            buffer.removeFirst(5 + len)
        }
        return out
    }
    public static func serialNumber(_ data: [UInt8]) -> String? {
        guard data.count == 4 else { return nil }
        var s = ""
        for b in data.reversed() {
            let hi = Int(b >> 4), lo = Int(b & 0x0F)
            guard hi <= 9, lo <= 9 else { return nil }
            s += "\(hi)\(lo)"
        }
        return s
    }
}
