import Foundation

public enum MIDIValueText {
    public static func text(_ value: Int) -> String {
        let v = min(127, max(0, value))
        let p = Int((Double(v) / 127 * 100).rounded())
        return "\(v) (\(p)%)"
    }
    public static func value(level: Double) -> Int {
        Int((min(1, max(0, level)) * 127).rounded())
    }
}
