import Foundation

public enum MIDIValueText {
    public static func text(_ value: Int) -> String {
        let v = value.clamped(to: 0...127)
        let p = Int((Double(v) / 127 * 100).rounded())
        return "\(v) (\(p)%)"
    }
    
    public static func value(level: Double) -> Int {
        let clampedLevel = level.clamped(to: 0...1)
        let midiValue = Int((clampedLevel * 127).rounded())
        return midiValue
    }
}
