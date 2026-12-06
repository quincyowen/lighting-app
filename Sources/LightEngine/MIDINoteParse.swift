import Foundation

public enum MIDINoteParse {
    public static func parse(_ name: String) -> Int? {
        let t = name.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return nil }
        
        let chars = Array(t)
        guard chars.count >= 2 else { return nil }
        
        let letterValue: Int?
        switch chars[0].uppercased() {
        case "C": letterValue = 0
        case "D": letterValue = 2
        case "E": letterValue = 4
        case "F": letterValue = 5
        case "G": letterValue = 7
        case "A": letterValue = 9
        case "B": letterValue = 11
        default: return nil
        }
        
        var accidental = 0
        var startIndex = 1
        if chars[1] == "#" {
            accidental = 1
            startIndex = 2
        } else if chars[1] == "b" {
            accidental = -1
            startIndex = 2
        }
        
        guard let octaveString = String(chars[startIndex...]), let octave = Int(octaveString) else {
            return nil
        }
        
        let note = (octave + 1) * 12 + letterValue + accidental
        if note < 0 || note > 127 {
            return nil
        }
        
        return note
    }
}
