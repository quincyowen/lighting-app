import Foundation

public enum MIDINoteName {
    public static func name(_ note: Int, middleCOctave: Int) -> String {
        guard note >= 0 && note <= 127 else {
            return ""
        }
        
        let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let octave = note / 12 - 5 + middleCOctave
        return names[note % 12] + "\(octave)"
    }
    
    public static func number(_ name: String, middleCOctave: Int) -> Int? {
        let s = name.uppercased()
        
        // Extract pitch part (leading non-digit characters)
        var pitchEndIndex = s.endIndex
        for i in s.indices {
            let char = s[i]
            if char >= "0" && char <= "9" || char == "-" {
                pitchEndIndex = i
                break
            }
        }
        let pitchPart = String(s[..<pitchEndIndex])
        
        // Extract octave part (remaining characters)
        let octavePart = String(s[pitchEndIndex...])
        guard let octave = Int(octavePart) else {
            return nil
        }
        
        let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        guard let index = names.firstIndex(of: pitchPart) else {
            return nil
        }
        
        let n = (octave - middleCOctave + 5) * 12 + index
        return (n >= 0 && n <= 127) ? n : nil
    }
}