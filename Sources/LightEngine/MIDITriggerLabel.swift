import Foundation

public enum MIDITriggerLabel {
    public static func noteName(_ note: Int) -> String {
        let noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        if note < 0 || note > 127 {
            return "?"
        }
        let octave = note / 12 - 1
        let noteName = noteNames[note % 12]
        return "\(noteName)\(octave)"
    }

    public static func label(channel: Int, kind: String, number: Int) -> String {
        let channelPart: String
        if channel < 1 || channel > 16 {
            channelPart = "Ch ?"
        } else {
            channelPart = "Ch \(channel)"
        }

        let kindPart: String
        switch kind.lowercased() {
        case "note":
            kindPart = "Note \(number) (\(noteName(number)))"
        case "cc":
            kindPart = "CC \(number)"
        case "program":
            kindPart = "PC \(number)"
        default:
            kindPart = "\(kind) \(number)"
        }

        return "\(channelPart) · \(kindPart)"
    }
}
