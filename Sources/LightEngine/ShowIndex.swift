import Foundation

struct Slot {
    var key: FixtureAttribute
    var kind: AttributeKind
    var fadeable: Bool
    var resolution: Resolution
    var universe: Int
    var address: Int
    var defaultValue: Double
    var invert: Bool
}

/// Validated lookup tables for a show. Constructing this is the show's lint step.
final class ShowIndex {
    let show: Show
    let fixtures: [String: Fixture]
    let types: [String: FixtureType]
    let groups: [String: Group]
    let presets: [String: Preset]
    let cues: [String: Cue]
    let playbacks: [String: Playback]
    let slots: [FixtureAttribute: Slot]
    let slotsByFixture: [String: [Slot]]
    let defaults: [FixtureAttribute: Double]
    let universes: [Int]

    init(_ show: Show) throws {
        self.show = show
        fixtures = try Self.unique(show.fixtures.map { ($0.id, $0) }, label: "fixture")
        types = try Self.unique(show.fixtureTypes.map { ($0.id, $0) }, label: "fixture type")
        groups = try Self.unique(show.groups.map { ($0.id, $0) }, label: "group")
        presets = try Self.unique(show.presets.map { ($0.id, $0) }, label: "preset")
        cues = try Self.unique(show.cues.map { ($0.id, $0) }, label: "cue")
        playbacks = try Self.unique(show.playbacks.map { ($0.id, $0) }, label: "playback")

        var built: [FixtureAttribute: Slot] = [:]
        var byFixture: [String: [Slot]] = [:]
        var occupied: [Int: Set<Int>] = [:]
        var universeSet: Set<Int> = []
        var addressOwners: [Int: [Int: String]] = [:]

        for fixture in show.fixtures {
            guard let type = types[fixture.typeID] else {
                throw LightError("Fixture \(fixture.id) uses unknown type \(fixture.typeID)")
            }
            guard let mode = type.modes.first(where: { $0.id == fixture.modeID }) else {
                throw LightError("Fixture \(fixture.id) uses unknown mode \(fixture.modeID) on \(type.id)")
            }
            if fixture.universe < 1 || fixture.universe > 63999 {
                throw LightError("Fixture \(fixture.id) universe \(fixture.universe) is outside 1...63999")
            }
            if fixture.address < 1 || fixture.address > 512 {
                throw LightError("Fixture \(fixture.id) address \(fixture.address) is outside 1...512")
            }
            var seenAttributes: Set<String> = []
            var address = fixture.address
            var fixtureSlots: [Slot] = []
            for channel in mode.channels {
                let width = channel.resolution.footprint
                let end = address + width - 1
                if end > 512 {
                    throw LightError("Fixture \(fixture.id) runs past DMX address 512 (ends at \(end))")
                }
                for used in address...end {
                    if let owner = addressOwners[fixture.universe]?[used] {
                        let otherShares = show.fixtures.first { $0.id == owner }?.sharedAddress == true
                        if !(fixture.sharedAddress && otherShares) {
                            throw LightError("DMX \(fixture.universe).\(used) is patched more than once (fixture \(fixture.id))")
                        }
                    } else {
                        addressOwners[fixture.universe, default: [:]][used] = fixture.id
                        occupied[fixture.universe, default: []].insert(used)
                    }
                }
                universeSet.insert(fixture.universe)
                if channel.gap {
                    address += width
                    continue
                }
                if channel.attribute.isEmpty {
                    throw LightError("Fixture type \(type.id) mode \(mode.id) has a channel with no attribute")
                }
                if !seenAttributes.insert(channel.attribute).inserted {
                    throw LightError("Fixture type \(type.id) mode \(mode.id) repeats attribute \(channel.attribute)")
                }
                let key = FixtureAttribute(fixture: fixture.id, attribute: channel.attribute)
                let slot = Slot(
                    key: key,
                    kind: channel.kind,
                    fadeable: channel.fadeable,
                    resolution: channel.resolution,
                    universe: fixture.universe,
                    address: address,
                    defaultValue: clamp01(channel.defaultValue),
                    invert: channel.invert
                )
                built[key] = slot
                fixtureSlots.append(slot)
                address += width
            }
            byFixture[fixture.id] = fixtureSlots
        }

        for group in show.groups {
            for id in group.fixtureIDs where fixtures[id] == nil {
                throw LightError("Group \(group.id) references unknown fixture \(id)")
            }
            for child in group.childGroupIDs where groups[child] == nil {
                throw LightError("Group \(group.id) references unknown group \(child)")
            }
            if GroupMath.containsCycle(group.id, groups: groups) {
                throw LightError("Group \(group.id) contains itself")
            }
        }
        for preset in show.presets {
            try Self.checkValues(
                groupValues: preset.groupValues,
                fixtureValues: preset.fixtureValues,
                groups: groups,
                fixtures: fixtures,
                slots: built,
                label: "Preset \(preset.id)"
            )
            try Self.checkEffects(preset.effects, fixtures: fixtures, groups: groups, label: "Preset \(preset.id)")
        }
        for cue in show.cues {
            for presetID in cue.presets where presets[presetID] == nil {
                throw LightError("Cue \(cue.id) references unknown preset \(presetID)")
            }
            if let scope = cue.fullRigGroup, groups[scope] == nil {
                throw LightError("Cue \(cue.id) full-rig group \(scope) does not exist")
            }
            for fixtureID in cue.blackoutWhileMoving where fixtures[fixtureID] == nil {
                throw LightError("Cue \(cue.id) blackout-while-moving references unknown fixture \(fixtureID)")
            }
            try Self.checkValues(
                groupValues: cue.groupValues,
                fixtureValues: cue.fixtureValues,
                groups: groups,
                fixtures: fixtures,
                slots: built,
                label: "Cue \(cue.id)"
            )
            try Self.checkLinks(cue.links, cues: cues, playbacks: playbacks, label: "Cue \(cue.id)")
            try Self.checkEffects(cue.effects, fixtures: fixtures, groups: groups, label: "Cue \(cue.id)")
        }
        for playback in show.playbacks {
            if playback.priority >= 1_000_000 {
                throw LightError("Playback \(playback.id) priority \(playback.priority) is reserved for the programmer")
            }
            if playback.cueIDs.isEmpty {
                throw LightError("Playback \(playback.id) has no cues")
            }
            for cueID in playback.cueIDs where cues[cueID] == nil {
                throw LightError("Playback \(playback.id) references unknown cue \(cueID)")
            }
            try Self.checkLinks(playback.links, cues: cues, playbacks: playbacks, label: "Playback \(playback.id)")
        }
        var pageIDs: Set<Int> = []
        for page in show.pages {
            if !pageIDs.insert(page.id).inserted {
                throw LightError("Duplicate page id \(page.id)")
            }
            for id in page.playbackIDs where playbacks[id] == nil {
                throw LightError("Page \(page.id) references unknown playback \(id)")
            }
        }
        for binding in show.midi {
            if binding.channel < 1 || binding.channel > 16 {
                throw LightError("MIDI binding channel \(binding.channel) is outside 1...16")
            }
            if binding.note < 0 || binding.note > 127 {
                throw LightError("MIDI note \(binding.note) is outside 0...127")
            }
            if let id = binding.playbackID, playbacks[id] == nil {
                throw LightError("MIDI note \(binding.note) references unknown playback \(id)")
            }
        }

        slots = built
        slotsByFixture = byFixture
        defaults = Dictionary(uniqueKeysWithValues: built.map { ($0.key, $0.value.defaultValue) })
        universes = universeSet.sorted()
    }

    func isIntensity(_ key: FixtureAttribute) -> Bool {
        slots[key]?.kind == .intensity
    }

    func isFadeable(_ key: FixtureAttribute) -> Bool {
        slots[key]?.fadeable ?? true
    }

    func intensityKeys(_ fixture: String) -> [FixtureAttribute] {
        (slotsByFixture[fixture] ?? []).filter { $0.kind == .intensity }.map(\.key)
    }

    func slotsInScope(_ cue: Cue) -> [Slot] {
        if cue.fullRig {
            if let groupID = cue.fullRigGroup, let group = groups[groupID] {
                return GroupMath.orderedMembers(group, groups: groups).flatMap { slotsByFixture[$0] ?? [] }
            }
            return slots.values.sorted { $0.key < $1.key }
        }
        return []
    }

    private static func unique<T>(_ pairs: [(String, T)], label: String) throws -> [String: T] {
        var map: [String: T] = [:]
        for (id, value) in pairs {
            if id.isEmpty { throw LightError("A \(label) is missing an id") }
            if map[id] != nil { throw LightError("Duplicate \(label) id \(id)") }
            map[id] = value
        }
        return map
    }

    private static func checkValues(
        groupValues: [String: [String: CueCell]],
        fixtureValues: [String: [String: CueCell]],
        groups: [String: Group],
        fixtures: [String: Fixture],
        slots: [FixtureAttribute: Slot],
        label: String
    ) throws {
        for groupID in groupValues.keys where groups[groupID] == nil {
            throw LightError("\(label) references unknown group \(groupID)")
        }
        for (fixtureID, attributes) in fixtureValues {
            guard fixtures[fixtureID] != nil else {
                throw LightError("\(label) references unknown fixture \(fixtureID)")
            }
            for attribute in attributes.keys {
                let key = FixtureAttribute(fixture: fixtureID, attribute: attribute)
                if slots[key] == nil {
                    throw LightError("\(label) sets \(fixtureID).\(attribute), which that fixture does not have")
                }
            }
        }
    }

    private static func checkEffects(
        _ effects: [CueEffect],
        fixtures: [String: Fixture],
        groups: [String: Group],
        label: String
    ) throws {
        for effect in effects {
            for id in effect.fixtureIDs where fixtures[id] == nil {
                throw LightError("\(label) effect \(effect.id) references unknown fixture \(id)")
            }
            for id in effect.groupIDs where groups[id] == nil {
                throw LightError("\(label) effect \(effect.id) references unknown group \(id)")
            }
        }
    }

    private static func checkLinks(
        _ links: [LinkedAction],
        cues: [String: Cue],
        playbacks: [String: Playback],
        label: String
    ) throws {
        for link in links {
            if link.delay < 0 {
                throw LightError("\(label) link \(link.id) has a negative delay")
            }
            if link.playbackID == nil && link.cueID == nil {
                throw LightError("\(label) link \(link.id) needs a playback or a cue")
            }
            if let playbackID = link.playbackID, playbacks[playbackID] == nil {
                throw LightError("\(label) link \(link.id) references unknown playback \(playbackID)")
            }
            if let cueID = link.cueID {
                guard cues[cueID] != nil else {
                    throw LightError("\(label) link \(link.id) references unknown cue \(cueID)")
                }
                if let playbackID = link.playbackID {
                    guard playbacks[playbackID]?.cueIDs.contains(cueID) == true else {
                        throw LightError("\(label) link \(link.id) cue \(cueID) is not on playback \(playbackID)")
                    }
                } else {
                    let owners = playbacks.values.filter { $0.cueIDs.contains(cueID) }
                    if owners.count != 1 {
                        throw LightError("\(label) link \(link.id) cue \(cueID) needs one playback")
                    }
                }
            }
            switch link.verb {
            case .goto:
                if link.cueNumber == nil && link.cueID == nil {
                    throw LightError("\(label) link \(link.id) goto needs a cue")
                }
                if let number = link.cueNumber, number < 1 {
                    throw LightError("\(label) link \(link.id) goto cue \(number) is not 1-based")
                }
                if let playbackID = link.playbackID, let number = link.cueNumber, let playback = playbacks[playbackID], number > playback.cueIDs.count {
                    throw LightError("\(label) link \(link.id) goto \(number) is past the end of \(playbackID)")
                }
            case .fader:
                guard let level = link.level, level >= 0, level <= 1 else {
                    throw LightError("\(label) link \(link.id) fader needs a level from 0 to 1")
                }
            case .go, .back, .activate, .toggle, .release:
                break
            }
        }
    }
}
