import Foundation

/// A cue appended to the operator playback.
public struct OperatorRecording: Equatable {
    public var show: Show
    public var cueID: String
    public var playbackID: String
    public var name: String
}

/// Records the programmer into a named cue on one playback list.
public enum OperatorCue {
    /// Playback created the first time the operator records a look.
    public static let playbackID = "operator"

    /// Programmer values that belong to fixtures in the show, clamped to 0...1.
    public static func storedValues(_ programmer: [String: [String: Double]], in show: Show) -> [String: [String: Double]] {
        let known = Set(show.fixtures.map(\.id))
        var values: [String: [String: Double]] = [:]
        for (fixture, attributes) in programmer where known.contains(fixture) {
            let cells = attributes.mapValues { clamp01($0) }
            if !cells.isEmpty { values[fixture] = cells }
        }
        return values
    }

    /// Appends a new cue. An empty name becomes "Cue N". A nil playback creates the Operator list.
    public static func record(
        show: Show,
        programmer: [String: [String: Double]],
        name: String,
        fade: Double,
        playbackID: String? = nil
    ) throws -> OperatorRecording {
        let values = storedValues(programmer, in: show)
        guard !values.isEmpty else { throw LightError("The programmer is empty") }

        let time = max(0, fade)
        var copy = show
        let fallback = "Cue \(copy.cues.count + 1)"
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = trimmed.isEmpty ? fallback : trimmed
        var taken = Set(copy.cues.map(\.id))
        let cueID = uniqueID(title, taken: taken)
        taken.insert(cueID)
        copy.cues.append(Cue(id: cueID, name: title, fadeIn: time, fadeOut: time, fixtureValues: values.mapValues { $0.mapValues { CueCell(value: $0) } }))

        let listID: String
        if let playbackID {
            guard copy.playbacks.contains(where: { $0.id == playbackID }) else {
                throw LightError("That cue list is not in the show")
            }
            listID = playbackID
        } else if let existing = copy.playbacks.first(where: { !LiveLayout.isBoardPlayback($0.id) }) {
            listID = existing.id
        } else {
            listID = "list"
            copy.playbacks.append(Playback(
                id: listID,
                name: "Cue list 1",
                priority: 10,
                cueIDs: [],
                tracking: false,
                moveInBlack: false,
                fader: 1,
                button: .go
            ))
        }
        if let index = copy.playbacks.firstIndex(where: { $0.id == listID }) {
            copy.playbacks[index].cueIDs.append(cueID)
        }
        if copy.pages.isEmpty {
            copy.pages = [Page(id: 1, name: "Main", playbackIDs: [listID])]
        } else if !copy.pages[0].playbackIDs.contains(listID) {
            copy.pages[0].playbackIDs.append(listID)
        }
        return OperatorRecording(show: copy, cueID: cueID, playbackID: listID, name: title)
    }

    /// Update replaces attributes the programmer is touching. Merge adds only attributes the cue does not store yet.
    public static func apply(show: Show, cueID: String, programmer: [String: [String: Double]], mode: StoreMode) throws -> Show {
        guard mode == .update || mode == .merge else {
            throw LightError("Update and merge need an existing cue")
        }
        let values = storedValues(programmer, in: show)
        guard !values.isEmpty else { throw LightError("The programmer is empty") }
        guard let index = show.cues.firstIndex(where: { $0.id == cueID }) else {
            throw LightError("Select a cue to update")
        }
        var copy = show
        copy.cues[index] = ConsoleParity.write(copy.cues[index], mode: mode, programmer: values)
        return copy
    }

    private static func uniqueID(_ base: String, taken: Set<String>) -> String {
        let root = slug(base)
        let start = root.isEmpty ? "cue" : root
        if !taken.contains(start) { return start }
        var number = 2
        while taken.contains("\(start)-\(number)") { number += 1 }
        return "\(start)-\(number)"
    }
}
