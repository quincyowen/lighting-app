import Foundation

extension Engine {
    /// One cue per song section: the palette rotates across the targets, dimmer and gobo spin follow the section's energy.
    public func buildSongLook(song: String, sections: [String], palette: [String], energies: [Double], targets: [String], fade: Double = 2) -> [Cue] {
        let colors = PaletteLook.colors(palette)
        let fixtures = resolveTargets(targets)
        if colors.isEmpty || sections.isEmpty || fixtures.isEmpty { return [] }
        var cues = SongCues.build(song: song, sections: sections, look: [:], energies: energies, fade: fade)
        var any = false
        for i in cues.indices {
            let e = i < energies.count ? min(max(energies[i], 0), 1) : 0.5
            let levels = EnergyScale.levels(e)
            for (j, f) in fixtures.enumerated() {
                let channelList = channels(of: f)
                let attrs = Set(channelList.map { $0.attribute })
                var values: [String: Double] = [:]
                if attrs.contains("dimmer") { values["dimmer"] = levels.intensity }
                if attrs.contains("red") {
                    let c = colors[(i + j) % colors.count]
                    values["red"] = Double(c[0]) / 255
                    values["green"] = Double(c[1]) / 255
                    values["blue"] = Double(c[2]) / 255
                    if attrs.contains("white") { values["white"] = 0 }
                    if attrs.contains("amber") { values["amber"] = 0 }
                }
                if let spin = channelList.first(where: { $0.kind == .gobo && ($0.attribute.lowercased().contains("rot") || $0.attribute.lowercased().contains("spin")) }) {
                    values[spin.attribute] = levels.goboSpin
                }
                if !values.isEmpty {
                    cues[i].fixtureValues[f] = values.mapValues { CueCell(value: $0) }
                    any = true
                }
            }
        }
        return any ? cues : []
    }
}
