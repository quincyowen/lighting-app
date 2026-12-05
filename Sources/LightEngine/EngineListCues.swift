import Foundation

public struct CueSummary: Equatable {
    public var id: String
    public var name: String
    public var fadeIn: Double
    public var fixtureCount: Int
    public var playbacks: [String]
}

extension Engine {
    /// The show's cues with the playbacks that use them, optionally filtered by part of the name or id.
    public func cueSummaries(matching text: String? = nil) -> [CueSummary] {
        let needle = text?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        return show.cues.compactMap { cue in
            if !needle.isEmpty && !cue.name.lowercased().contains(needle) && !cue.id.lowercased().contains(needle) { return nil }
            return CueSummary(id: cue.id, name: cue.name, fadeIn: cue.fadeIn,
                              fixtureCount: cue.fixtureValues.count + cue.groupValues.count,
                              playbacks: show.playbacks.filter { $0.cueIDs.contains(cue.id) }.map { $0.id })
        }
    }
}
