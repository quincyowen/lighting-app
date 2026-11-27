import Foundation

public enum CloneProgramming {
    public static func clone(_ cues: [String: [String: [String: Double]]], from source: String, to target: String, overwrite: Bool) -> [String: [String: [String: Double]]] {
        var result = cues
        for (cueID, fixtures) in cues {
            if fixtures[source] == nil || fixtures[source]?.isEmpty == true {
                continue
            }
            var dst: [String: Double] = overwrite ? [:] : (fixtures[target] ?? [:])
            for (attr, v) in fixtures[source]! {
                if overwrite || dst[attr] == nil {
                    dst[attr] = v
                }
            }
            result[cueID]![target] = dst
        }
        return result
    }
    
    public static func cuesTouched(_ cues: [String: [String: [String: Double]]], by fixture: String) -> [String] {
        let cueIds = cues.compactMap { cueID, fixtures in
            if let fixtureData = fixtures[fixture], !fixtureData.isEmpty {
                return cueID
            }
            return nil
        }
        return cueIds.sorted()
    }
}