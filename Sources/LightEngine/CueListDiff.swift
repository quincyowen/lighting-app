import Foundation

public struct DiffCue: Equatable {
    public var number: Double
    public var label: String
    public var fade: Double
    public init(number: Double, label: String, fade: Double) {
        self.number = number
        self.label = label
        self.fade = fade
    }
}

public enum CueListDiff {
    public static func text(_ value: Double) -> String {
        if value == value.rounded() {
            return "\(Int(value))"
        } else {
            return "\(value)"
        }
    }
    
    public static func diff(old: [DiffCue], new: [DiffCue]) -> [String] {
        // Process old cues to handle duplicates (keep first occurrence)
        var oldDict: [Double: DiffCue] = [:]
        for cue in old {
            if oldDict[cue.number] == nil {
                oldDict[cue.number] = cue
            }
        }
        
        // Process new cues to handle duplicates (keep first occurrence)
        var newDict: [Double: DiffCue] = [:]
        for cue in new {
            if newDict[cue.number] == nil {
                newDict[cue.number] = cue
            }
        }
        
        // Get all unique numbers from both lists
        let allNumbers = Set(oldDict.keys).union(newDict.keys).sorted()
        
        var result: [String] = []
        
        for number in allNumbers {
            let oldCue = oldDict[number]
            let newCue = newDict[number]
            
            if oldCue == nil && newCue != nil {
                // Only in new
                result.append("+ \(text(number)) \(newCue!.label)")
            } else if oldCue != nil && newCue == nil {
                // Only in old
                result.append("- \(text(number)) \(oldCue!.label)")
            } else if oldCue != nil && newCue != nil {
                // In both - check for differences
                var changes: [String] = []
                
                if oldCue!.label != newCue!.label {
                    changes.append("label \"\(oldCue!.label)\" → \"\(newCue!.label)\"")
                }
                
                if oldCue!.fade != newCue!.fade {
                    changes.append("fade \(text(oldCue!.fade))s → \(text(newCue!.fade))s")
                }
                
                if !changes.isEmpty {
                    result.append("~ \(text(number)) \(changes.joined(separator: ", "))")
                }
            }
        }
        
        return result
    }
}