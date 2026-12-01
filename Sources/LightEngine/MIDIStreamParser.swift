import Foundation

public struct MIDIStreamParser {
    private var status: UInt8? = nil
    private var data: [UInt8] = []
    private var inSysEx = false
    public init() {}
    private func needed(_ s: UInt8) -> Int {
        switch s {
        case 0xC0...0xDF, 0xF1, 0xF3: return 1
        case 0xF6: return 0
        default: return 2
        }
    }
    public mutating func feed(_ bytes: [UInt8]) -> [[UInt8]] {
        var out: [[UInt8]] = []
        for b in bytes {
            if b >= 0xF8 { out.append([b]); continue }
            if b >= 0x80 { inSysEx = false }
            if inSysEx { continue }
            if b == 0xF0 { inSysEx = true; status = nil; data = []; continue }
            if b >= 0x80 {
                data = []
                switch b {
                case 0x80...0xEF, 0xF1, 0xF2, 0xF3: status = b
                case 0xF6: status = nil; out.append([b])
                default: status = nil
                }
                continue
            }
            guard let s = status else { continue }
            data.append(b)
            if data.count == needed(s) {
                out.append([s] + data)
                data = []
                if s >= 0xF0 { status = nil }
            }
        }
        return out
    }
}
