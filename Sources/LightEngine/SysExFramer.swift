import Foundation

public struct SysExFramer {
    private let maxLength: Int
    private var buffer: [UInt8]? = nil
    public init(maxLength: Int) { self.maxLength = max(2, maxLength) }
    public mutating func feed(_ bytes: [UInt8]) -> [[UInt8]] {
        var out: [[UInt8]] = []
        for b in bytes {
            if b == 0xF0 { buffer = [0xF0]; continue }
            guard var m = buffer else { continue }
            if b >= 0xF8 { continue }
            if b >= 0x80 && b != 0xF7 { buffer = nil; continue }
            if m.count + 1 > maxLength { buffer = nil; continue }
            m.append(b)
            if b == 0xF7 { out.append(m); buffer = nil } else { buffer = m }
        }
        return out
    }
}
