import Foundation

public enum MackieControl {
    public static func lcd(offset: Int, text: String) -> [UInt8]? {
        guard (0...111).contains(offset) else { return nil }
        var bytes: [UInt8] = []
        for ch in text {
            if bytes.count == 112 - offset { break }
            if let a = ch.asciiValue, a >= 0x20, a <= 0x7E { bytes.append(a) } else { bytes.append(0x3F) }
        }
        return [0xF0, 0x00, 0x00, 0x66, 0x14, 0x12, UInt8(offset)] + bytes + [0xF7]
    }
    public static func strip(channel: Int, row: Int, text: String) -> [UInt8]? {
        guard (0...7).contains(channel), (0...1).contains(row) else { return nil }
        var t = String(text.prefix(7))
        while t.count < 7 { t += " " }
        return lcd(offset: row * 56 + channel * 7, text: t)
    }
    public static func vpotRing(channel: Int, mode: Int, position: Int, center: Bool) -> [UInt8]? {
        guard (0...7).contains(channel), (0...3).contains(mode), (0...11).contains(position) else { return nil }
        return [0xB0, UInt8(0x30 + channel), UInt8((center ? 0x40 : 0) | (mode << 4) | position)]
    }
    public static func buttonLED(note: UInt8, state: Int) -> [UInt8] {
        let v: UInt8 = state == 1 ? 0x7F : (state == 2 ? 0x01 : 0x00)
        return [0x90, note & 0x7F, v]
    }
}
