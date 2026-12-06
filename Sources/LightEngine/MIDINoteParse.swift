import Foundation

public enum MIDINoteParse {
    public static func parse(_ name: String) -> Int? {
        let chars = Array(name.trimmingCharacters(in: .whitespacesAndNewlines))
        guard let first = chars.first else { return nil }
        let pitch: Int
        switch String(first).uppercased() {
        case "C": pitch = 0
        case "D": pitch = 2
        case "E": pitch = 4
        case "F": pitch = 5
        case "G": pitch = 7
        case "A": pitch = 9
        case "B": pitch = 11
        default: return nil
        }
        var index = 1
        var accidental = 0
        if index < chars.count {
            if chars[index] == "#" { accidental = 1; index += 1 }
            else if chars[index] == "b" { accidental = -1; index += 1 }
        }
        guard let octave = Int(String(chars[index...])) else { return nil }
        let note = (octave + 1) * 12 + pitch + accidental
        return (0...127).contains(note) ? note : nil
    }
}
