import Foundation

public struct SMFMeta: Equatable {
    public var track: Int
    public var tick: Int
    public var type: UInt8
    public var data: [UInt8]
    public init(track: Int, tick: Int, type: UInt8, data: [UInt8]) { self.track = track; self.tick = tick; self.type = type; self.data = data }
}

public enum SMFReader {
    public static func readVarLen(_ bytes: [UInt8], at index: Int) -> [Int]? {
        var v = 0
        var i = index
        for n in 1...4 {
            guard i >= 0, i < bytes.count else { return nil }
            let b = bytes[i]
            v = v << 7 | Int(b & 0x7F)
            i += 1
            if b < 0x80 { return [v, n] }
        }
        return nil
    }
    private static func be(_ b: [UInt8], _ i: Int, _ n: Int) -> Int {
        var v = 0
        for k in 0..<n { v = v << 8 | Int(b[i + k]) }
        return v
    }
    public static func header(_ bytes: [UInt8]) -> [Int]? {
        guard bytes.count >= 14, Array(bytes[0..<4]) == Array("MThd".utf8) else { return nil }
        let len = be(bytes, 4, 4)
        guard len >= 6, 8 + len <= bytes.count else { return nil }
        return [be(bytes, 8, 2), be(bytes, 10, 2), be(bytes, 12, 2)]
    }
    public static func metaEvents(_ bytes: [UInt8]) -> [SMFMeta]? {
        guard header(bytes) != nil else { return nil }
        var pos = 8 + be(bytes, 4, 4)
        var out: [SMFMeta] = []
        var track = 0
        while pos < bytes.count {
            guard pos + 8 <= bytes.count else { return nil }
            let id = Array(bytes[pos..<(pos + 4)])
            let len = be(bytes, pos + 4, 4)
            let start = pos + 8, end = start + len
            guard end <= bytes.count else { return nil }
            if id == Array("MTrk".utf8) {
                let body = Array(bytes[start..<end])
                guard let ev = readTrack(body, track) else { return nil }
                out += ev
                track += 1
            }
            pos = end
        }
        return out
    }
    private static func readTrack(_ b: [UInt8], _ t: Int) -> [SMFMeta]? {
        var i = 0, tick = 0
        var running: UInt8?
        var out: [SMFMeta] = []
        while i < b.count {
            guard let d = readVarLen(b, at: i) else { return nil }
            tick += d[0]; i += d[1]
            guard i < b.count else { return nil }
            let s = b[i]
            if s == 0xFF {
                guard i + 1 < b.count, let l = readVarLen(b, at: i + 2) else { return nil }
                let type = b[i + 1]
                let ds = i + 2 + l[1], de = ds + l[0]
                guard de <= b.count else { return nil }
                out.append(SMFMeta(track: t, tick: tick, type: type, data: Array(b[ds..<de])))
                i = de
            } else if s == 0xF0 || s == 0xF7 {
                guard let l = readVarLen(b, at: i + 1) else { return nil }
                let de = i + 1 + l[1] + l[0]
                guard de <= b.count else { return nil }
                i = de
                running = nil
            } else if s >= 0x80 {
                guard s <= 0xEF else { return nil }
                running = s
                let n = (s >= 0xC0 && s <= 0xDF) ? 1 : 2
                guard i + 1 + n <= b.count else { return nil }
                i += 1 + n
            } else {
                guard let r = running else { return nil }
                let n = (r >= 0xC0 && r <= 0xDF) ? 1 : 2
                guard i + n <= b.count else { return nil }
                i += n
            }
        }
        return out
    }
}
