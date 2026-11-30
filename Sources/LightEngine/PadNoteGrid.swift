import Foundation

public enum PadNoteGrid {
    /// layout \"launchpad\" (programmer mode) or \"apcmini\". row 0 is the bottom row, col 0 the left column.
    public static func note(layout: String, row: Int, col: Int) -> Int?
    {
        guard row >= 0 && row <= 7 && col >= 0 && col <= 7 else {
            return nil
        }
        
        switch layout.lowercased() {
        case "launchpad":
            return 11 + row * 10 + col
        case "apcmini":
            return row * 8 + col
        default:
            return nil
        }
    }
    
    /// [row, col] for a note.
    public static func cell(layout: String, note: Int) -> [Int]?
    {
        switch layout.lowercased() {
        case "launchpad":
            guard note >= 11 && note <= 88 && note % 10 >= 1 && note % 10 <= 8 else {
                return nil
            }
            let row = note / 10 - 1
            let col = note % 10 - 1
            return [row, col]
        case "apcmini":
            guard note >= 0 && note <= 63 else {
                return nil
            }
            let row = note / 8
            let col = note % 8
            return [row, col]
        default:
            return nil
        }
    }
}