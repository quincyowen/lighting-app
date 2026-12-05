import Foundation

public enum SongCues {
    public static func labels(_ sections: [String]) -> [String] {
        var result: [String] = []
        var counts: [String: Int] = [:]
        
        // First pass: count occurrences
        for section in sections {
            let trimmed = section.trimmingCharacters(in: .whitespaces)
            counts[trimmed, default: 0] += 1
        }
        
        // Second pass: generate labels
        var occurrenceCount: [String: Int] = [:]
        for section in sections {
            let trimmed = section.trimmingCharacters(in: .whitespaces)
            let count = counts[trimmed]!
            
            if count == 1 || trimmed.last?.isNumber == true {
                result.append(trimmed)
            } else {
                occurrenceCount[trimmed, default: 0] += 1
                let occurrence = occurrenceCount[trimmed]!
                result.append("\(trimmed) \(occurrence)")
            }
        }
        
        return result
    }
    
    public static func slug(_ text: String) -> String {
        let chars = Array(text.lowercased())
        var result = ""
        var lastWasDash = false
        
        for char in chars {
            if char.isLetter || char.isNumber {
                result.append(char)
                lastWasDash = false
            } else {
                if !lastWasDash {
                    result.append("-")
                    lastWasDash = true
                }
            }
        }
        
        // Remove leading and trailing dashes
        result = result.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        
        return result
    }
    
    public static func build(song: String, sections: [String], look: [String: [String: Double]], energies: [Double], fade: Double = 2) -> [Cue] {
        let names = labels(sections)
        var cues: [Cue] = []
        
        for (i, name) in names.enumerated() {
            let e = i < energies.count ? min(max(energies[i], 0), 1) : 0.5
            let scale = 0.35 + 0.65 * e
            
            var fixtureValues: [String: [String: CueCell]] = [:]
            
            for (fixture, attributes) in look {
                var fixtureCues: [String: CueCell] = [:]
                
                for (attribute, value) in attributes {
                    let v = attribute == "dimmer" ? value * scale : value
                    fixtureCues[attribute] = CueCell(value: v)
                }
                
                fixtureValues[fixture] = fixtureCues
            }
            
            let id = "\(slug(song))-\(i + 1)"
            let cueName = "\(song) - \(name)"
            
            cues.append(Cue(id: id, name: cueName, fadeIn: fade, fadeOut: fade, fixtureValues: fixtureValues))
        }
        
        return cues
    }
}