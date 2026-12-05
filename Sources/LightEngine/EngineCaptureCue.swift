import Foundation

extension Engine {
    /// The current programmer look as a cue, optionally limited to some fixtures or groups.
    public func captureCue(id: String, name: String, fade: Double = 0, targets: [String] = []) -> Cue {
        let keep = Set(resolveTargets(targets))
        var values: [String: [String: CueCell]] = [:]
        for (fixture, attributes) in programmerSnapshot() where targets.isEmpty || keep.contains(fixture) {
            values[fixture] = attributes.mapValues { CueCell(value: $0) }
        }
        let time = max(fade, 0)
        return Cue(id: id, name: name, fadeIn: time, fadeOut: time, fixtureValues: values)
    }
}
