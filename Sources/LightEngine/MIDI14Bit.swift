import Foundation

public enum MIDI14Bit {
    public static func value(msb: Int, lsb: Int) -> Int? {
        guard msb >= 0 && msb <= 127, lsb >= 0 && lsb <= 127 else {
            return nil
        }
        return msb * 128 + lsb
    }
}
