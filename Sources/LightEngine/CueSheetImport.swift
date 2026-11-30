import Foundation

public struct ImportedCue: Equatable {
    public var number: Double
    public var label: String
    public var fade: Double
    public init(number: Double, label: String, fade: Double) {
        self.number = number
        self.label = label
        self.fade = fade
    }
}

public struct CueSheetResult: Equatable {
    public var cues: [ImportedCue]
    public var errors: [String]
    public init(cues: [ImportedCue], errors: [String]) {
        self.cues = cues
        self.errors = errors
    }
}

public enum CueSheetImport {
    /// rows[0] is the header row.
    public static func parse(_ rows: [[String]]) -> CueSheetResult? {
        // Check if we have at least one row (header)
        guard !rows.isEmpty else {
            return nil
        }
        
        let header = rows[0]
        
        // Find column indices
        let cueColumn = header.firstIndex { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().contains("cue") || $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "number" }
        let labelColumn = header.firstIndex { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().contains("label") || $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "name" }
        let fadeColumn = header.firstIndex { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().contains("fade") || $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "time" }
        
        // If no cue column found, return nil
        guard let cueColumnIndex = cueColumn else {
            return nil
        }
        
        var cues: [ImportedCue] = []
        var errors: [String] = []
        var seenNumbers: Set<Double> = []
        
        // Process data rows (starting from index 1, since index 0 is header)
        for (index, row) in rows.dropFirst().enumerated() {
            let rowIndex = index + 2 // Rows are numbered starting from 2
            
            // Skip rows where all cells are empty after trimming
            if row.allSatisfy({ $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) {
                continue
            }
            
            // Get cue number
            let cueText = row.indices.contains(cueColumnIndex) ? row[cueColumnIndex] : ""
            guard let cueNumber = Double(cueText.trimmingCharacters(in: .whitespacesAndNewlines)) else {
                errors.append("row \(rowIndex): bad cue number")
                continue
            }
            
            // Check for duplicates
            if seenNumbers.contains(cueNumber) {
                errors.append("row \(rowIndex): duplicate cue \(cueText)")
                continue
            }
            
            seenNumbers.insert(cueNumber)
            
            // Get label
            let labelText = labelColumn.flatMap { row.indices.contains($0) ? row[$0] : "" } ?? ""
            let label = labelText.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Get fade time
            let fadeText = fadeColumn.flatMap { row.indices.contains($0) ? row[$0] : "" } ?? ""
            let fadeValue: Double
            if fadeText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                fadeValue = 0
            } else if let fade = Double(fadeText.trimmingCharacters(in: .whitespacesAndNewlines)) {
                fadeValue = fade
            } else {
                errors.append("row \(rowIndex): bad fade")
                continue
            }
            
            cues.append(ImportedCue(number: cueNumber, label: label, fade: fadeValue))
        }
        
        // Sort cues by number ascending
        cues.sort { $0.number < $1.number }
        
        return CueSheetResult(cues: cues, errors: errors)
    }
}