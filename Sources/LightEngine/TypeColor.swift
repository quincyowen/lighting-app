import Foundation

public enum TypeColor {
    /// FNV-1a 32-bit hash of the lowercased name's UTF-8 bytes.
    public static func hash(_ name: String) -> UInt32 {
        var h: UInt32 = 2166136261
        for byte in name.lowercased().utf8 {
            h = h ^ UInt32(byte)
            h = h &* 16777619 // wrapping multiply
        }
        return h
    }
    
    /// Hue in degrees: Double(hash % 360).
    public static func hue(_ name: String) -> Double {
        return Double(hash(name) % 360)
    }
}