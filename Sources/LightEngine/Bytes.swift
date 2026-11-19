import Foundation

extension Data {
    mutating func appendLE16(_ value: UInt16) {
        append(UInt8(value & 0xFF))
        append(UInt8((value >> 8) & 0xFF))
    }

    mutating func appendBE16(_ value: UInt16) {
        append(UInt8((value >> 8) & 0xFF))
        append(UInt8(value & 0xFF))
    }

    mutating func writeBE16(_ value: UInt16, at offset: Int) {
        self[offset] = UInt8((value >> 8) & 0xFF)
        self[offset + 1] = UInt8(value & 0xFF)
    }

    mutating func writeBE32(_ value: UInt32, at offset: Int) {
        self[offset] = UInt8((value >> 24) & 0xFF)
        self[offset + 1] = UInt8((value >> 16) & 0xFF)
        self[offset + 2] = UInt8((value >> 8) & 0xFF)
        self[offset + 3] = UInt8(value & 0xFF)
    }

    mutating func replace(at offset: Int, _ bytes: [UInt8]) {
        for (index, byte) in bytes.enumerated() {
            self[offset + index] = byte
        }
    }

    func readLE16(_ offset: Int) -> UInt16 {
        UInt16(self[offset]) | (UInt16(self[offset + 1]) << 8)
    }

    func readBE16(_ offset: Int) -> UInt16 {
        (UInt16(self[offset]) << 8) | UInt16(self[offset + 1])
    }

    func readBE32(_ offset: Int) -> UInt32 {
        (UInt32(self[offset]) << 24)
            | (UInt32(self[offset + 1]) << 16)
            | (UInt32(self[offset + 2]) << 8)
            | UInt32(self[offset + 3])
    }
}

func cString(_ data: Data, _ offset: Int, _ length: Int) -> String {
    guard offset < data.count else { return "" }
    let end = min(data.count, offset + length)
    let bytes = Array(data[offset..<end])
    let trimmed = bytes.prefix { $0 != 0 }
    return String(bytes: trimmed, encoding: .utf8) ?? ""
}

enum DMXEncode {
    static func write(value: Double, resolution: Resolution, into buffer: inout [UInt8], address: Int) {
        let index = address - 1
        guard index >= 0, index < buffer.count else { return }
        switch resolution {
        case .bit8:
            buffer[index] = byte8(value)
        case .bit16:
            let pair = byte16(value)
            buffer[index] = pair.coarse
            if index + 1 < buffer.count { buffer[index + 1] = pair.fine }
        }
    }

    static func byte8(_ value: Double) -> UInt8 {
        UInt8((clamp01(value) * 255).rounded())
    }

    static func byte16(_ value: Double) -> (coarse: UInt8, fine: UInt8) {
        let raw = Int((clamp01(value) * 65535).rounded())
        return (UInt8((raw >> 8) & 0xFF), UInt8(raw & 0xFF))
    }
}
