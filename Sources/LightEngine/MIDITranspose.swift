import Foundation

public enum MIDITranspose {
    /// nil if note is outside 0...127 or the result is outside 0...127.
    public static func transpose(_ note: Int, semitones: Int) -> Int? {
        guard note >= 0 && note <= 127 else { return nil }
        let r = note + semitones
        return r >= 0 && r <= 127 ? r : nil
    }
    
    /// Octave number with middle C (60) = 4. nil outside 0...127.
    public static func octave(_ note: Int) -> Int? {
        guard note >= 0 && note <= 127 else { return nil }
        return note / 12 - 1
    }
    
    /// Same pitch class moved into octave `oct`. nil if note or the result is outside 0...127.
    public static func toOctave(_ note: Int, _ oct: Int) -> Int? {
        guard note >= 0 && note <= 127 else { return nil }
        let r = (oct + 1) * 12 + note % 12
        return r >= 0 && r <= 127 ? r : nil
    }
}
