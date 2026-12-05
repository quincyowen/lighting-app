import Foundation

public enum ShowCueImport {
    public static func decode(_ json: String) -> [Cue] {
        let trimmed = json.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let data = trimmed.data(using: .utf8) else {
            return []
        }
        
        // Try decoding as array of cues first
        do {
            let cues = try JSONDecoder().decode([Cue].self, from: data)
            return cues
        } catch {
            // If that fails, try decoding as single cue
            do {
                let cue = try JSONDecoder().decode(Cue.self, from: data)
                return [cue]
            } catch {
                return []
            }
        }
    }
    
    public static func unknownFixtures(_ cues: [Cue], in show: Show) -> [String] {
        let fixtureIds = Set(show.fixtures.map { $0.id })
        var unknownFixtures = Set<String>()
        
        for cue in cues {
            for fixtureId in cue.fixtureValues.keys {
                if !fixtureIds.contains(fixtureId) {
                    unknownFixtures.insert(fixtureId)
                }
            }
        }
        
        return Array(unknownFixtures).sorted()
    }
    
    public static func songName(_ cues: [Cue]) -> String? {
        guard !cues.isEmpty else {
            return nil
        }
        
        let names = cues.map { cue in
            if let range = cue.name.range(of: " - ") {
                return String(cue.name[..<range.lowerBound])
            } else {
                return ""
            }
        }
        
        guard !names.isEmpty else {
            return nil
        }
        
        let first = names[0]
        if names.allSatisfy({ $0 == first }) && !first.isEmpty {
            return first
        }
        
        return nil
    }
    
    public static func merged(_ show: Show, cues: [Cue], playbackName: String?) -> Show {
        var copy = show
        
        // Add or replace cues
        for cue in cues {
            if let index = copy.cues.firstIndex(where: { $0.id == cue.id }) {
                copy.cues[index] = cue
            } else {
                copy.cues.append(cue)
            }
        }
        
        // Handle playback creation
        if let name = playbackName?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty {
            let pid = name.lowercased().replacingOccurrences(of: "[^a-z0-9]", with: "-", options: .regularExpression).trimmingCharacters(in: CharacterSet(charactersIn: "-"))
            let id = pid.isEmpty ? "imported" : pid
            
            let ids = cues.map { $0.id }
            
            if let index = copy.playbacks.firstIndex(where: { $0.id == id }) {
                copy.playbacks[index].cueIDs = ids
                copy.playbacks[index].name = name
            } else {
                copy.playbacks.append(Playback(id: id, name: name, priority: 10, cueIDs: ids, moveInBlack: false))
            }
        }
        
        return copy
    }
}