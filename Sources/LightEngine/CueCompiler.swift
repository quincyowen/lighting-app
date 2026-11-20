import Foundation

struct BWMShape: Equatable {
    var initial: Double
    var final: Double
    var delay: Double
    var dimDown: Double
    var hold: Double
    var dimUp: Double

    func value(at elapsed: Double) -> Double {
        if elapsed < delay { return initial }
        let t = elapsed - delay
        if t < dimDown {
            let progress = dimDown <= 0 ? 1 : t / dimDown
            return initial * (1 - progress)
        }
        if t < dimDown + hold { return 0 }
        let up = t - dimDown - hold
        if dimUp <= 0 { return final }
        return final * min(1, up / dimUp)
    }

    var total: Double { delay + dimDown + hold + dimUp }
}

struct AttrProgram: Equatable {
    var from: Double
    var to: Double?
    var snap: Bool
    var start: Double
    var duration: Double
    var releasing: Bool
    var bwm: BWMShape?

    func evaluate(elapsed: Double) -> (value: Double, releaseProgress: Double) {
        if let bwm {
            return (bwm.value(at: elapsed), 0)
        }
        if elapsed < start {
            return (from, 0)
        }
        if releasing {
            if duration <= 0 { return (from, 1) }
            return (from, min(1, (elapsed - start) / duration))
        }
        let target = to ?? from
        if snap {
            return (elapsed >= start ? target : from, 0)
        }
        if duration <= 0 { return (target, 0) }
        let progress = min(1, (elapsed - start) / duration)
        return (from + (target - from) * progress, 0)
    }
}

struct OtherClaim {
    var priority: Int
    var serial: Int
}

enum CueCompiler {
    static func compile(
        playback: Playback,
        cues: [Cue],
        cueIndex: Int,
        index: ShowIndex,
        previousKeys: Set<FixtureAttribute>,
        fromLevels: [FixtureAttribute: Double],
        finalLevels: [FixtureAttribute: Double],
        others: [FixtureAttribute: OtherClaim],
        mySerial: Int
    ) throws -> [FixtureAttribute: AttrProgram] {
        let cue = cues[cueIndex]
        let cells = try expand(cue, index: index)
        let assert = try assertSet(cues: cues, cueIndex: cueIndex, tracking: playback.tracking, index: index, cells: cells)

        let mibFixtures = mibFixtureIDs(
            playback: playback,
            cue: cue,
            assert: assert,
            index: index,
            finalLevels: finalLevels
        )

        var mibKeys: Set<FixtureAttribute> = []
        var bwmFixtures: Set<String> = []
        for fixtureID in cue.blackoutWhileMoving {
            if shouldBlackoutWhileMoving(fixtureID, cue: cue, assert: assert, index: index, finalLevels: finalLevels, cells: cells) {
                bwmFixtures.insert(fixtureID)
            }
        }

        for key in assert.keys {
            let fixture = key.fixture
            guard mibFixtures.contains(fixture), !index.isIntensity(key), !bwmFixtures.contains(fixture) else { continue }
            if cells[key]?.overridesTiming == true { continue }
            if blocked(key, playback: playback, mySerial: mySerial, others: others) { continue }
            let current = fromLevels[key] ?? index.defaults[key] ?? 0
            if nearlyEqual(assert[key] ?? current, current) { continue }
            mibKeys.insert(key)
        }

        var intensityWaits: Set<String> = []
        for key in mibKeys {
            intensityWaits.insert(key.fixture)
        }

        var programs: [FixtureAttribute: AttrProgram] = [:]
        for key in assert.keys {
            let target = assert[key] ?? 0
            programs[key] = program(
                key: key,
                target: target,
                releasing: false,
                cue: cue,
                cell: cells[key],
                index: index,
                fromLevels: fromLevels,
                mib: mibKeys.contains(key),
                waitForMIB: intensityWaits.contains(key.fixture) && index.isIntensity(key),
                bwm: bwmFixtures.contains(key.fixture)
            )
        }
        for key in previousKeys where assert[key] == nil {
            programs[key] = program(
                key: key,
                target: nil,
                releasing: true,
                cue: cue,
                cell: cells[key],
                index: index,
                fromLevels: fromLevels,
                mib: false,
                waitForMIB: false,
                bwm: false
            )
        }
        return programs
    }

    static func expand(_ cue: Cue, index: ShowIndex) throws -> [FixtureAttribute: CueCell] {
        var cells: [FixtureAttribute: CueCell] = [:]
        for presetID in cue.presets {
            guard let preset = index.presets[presetID] else {
                throw LightError("Cue \(cue.id) references unknown preset \(presetID)")
            }
            try mergeBlock(groupValues: preset.groupValues, fixtureValues: preset.fixtureValues, into: &cells, index: index, label: "Preset \(preset.id)")
        }
        try mergeBlock(groupValues: cue.groupValues, fixtureValues: cue.fixtureValues, into: &cells, index: index, label: "Cue \(cue.id)")
        return cells
    }

    private static func assertSet(
        cues: [Cue],
        cueIndex: Int,
        tracking: Bool,
        index: ShowIndex,
        cells: [FixtureAttribute: CueCell]
    ) throws -> [FixtureAttribute: Double] {
        let cue = cues[cueIndex]
        if !tracking {
            return apply(cue, cells: cells, onto: [:], index: index)
        }
        var state: [FixtureAttribute: Double] = [:]
        for prior in 0..<cueIndex {
            let earlier = cues[prior]
            if earlier.cueOnly { continue }
            let earlierCells = try expand(earlier, index: index)
            state = apply(earlier, cells: earlierCells, onto: state, index: index)
        }
        return apply(cue, cells: cells, onto: state, index: index)
    }

    private static func apply(
        _ cue: Cue,
        cells: [FixtureAttribute: CueCell],
        onto base: [FixtureAttribute: Double],
        index: ShowIndex
    ) -> [FixtureAttribute: Double] {
        var state = base
        if cue.fullRig {
            for slot in index.slotsInScope(cue) {
                state[slot.key] = slot.defaultValue
            }
        }
        for (key, cell) in cells {
            if cell.release {
                state.removeValue(forKey: key)
            } else {
                state[key] = clamp01(cell.value)
            }
        }
        return state
    }

    private static func mergeBlock(
        groupValues: [String: [String: CueCell]],
        fixtureValues: [String: [String: CueCell]],
        into cells: inout [FixtureAttribute: CueCell],
        index: ShowIndex,
        label: String
    ) throws {
        for (groupID, attributes) in groupValues {
            guard let group = index.groups[groupID] else {
                throw LightError("\(label) references unknown group \(groupID)")
            }
            for fixtureID in GroupMath.orderedMembers(group, groups: index.groups) {
                for (attribute, cell) in attributes {
                    let key = FixtureAttribute(fixture: fixtureID, attribute: attribute)
                    guard index.slots[key] != nil else { continue }
                    cells[key] = cell
                }
            }
        }
        for (fixtureID, attributes) in fixtureValues {
            guard index.fixtures[fixtureID] != nil else {
                throw LightError("\(label) references unknown fixture \(fixtureID)")
            }
            for (attribute, cell) in attributes {
                let key = FixtureAttribute(fixture: fixtureID, attribute: attribute)
                guard index.slots[key] != nil else {
                    throw LightError("\(label) sets \(fixtureID).\(attribute), which that fixture does not have")
                }
                cells[key] = cell
            }
        }
    }

    private static func mibFixtureIDs(
        playback: Playback,
        cue: Cue,
        assert: [FixtureAttribute: Double],
        index: ShowIndex,
        finalLevels: [FixtureAttribute: Double]
    ) -> Set<String> {
        guard playback.moveInBlack, !cue.dontPrePosition else { return [] }
        var result: Set<String> = []
        let threshold = index.show.settings.mibThreshold
        var fixtures: Set<String> = []
        for key in assert.keys { fixtures.insert(key.fixture) }
        for fixtureID in fixtures {
            guard let fixture = index.fixtures[fixtureID], !fixture.neverMoveInBlack else { continue }
            if cue.blackoutWhileMoving.contains(fixtureID) { continue }
            let intensity = index.intensityKeys(fixtureID)
            guard !intensity.isEmpty else { continue }
            let current = intensity.map { finalLevels[$0] ?? 0 }.max() ?? 0
            let target = intensity.map { assert[$0] ?? 0 }.max() ?? 0
            guard current <= threshold, target > threshold, target > current + 0.000_001 else { continue }
            result.insert(fixtureID)
        }
        return result
    }

    private static func shouldBlackoutWhileMoving(
        _ fixtureID: String,
        cue: Cue,
        assert: [FixtureAttribute: Double],
        index: ShowIndex,
        finalLevels: [FixtureAttribute: Double],
        cells: [FixtureAttribute: CueCell]
    ) -> Bool {
        let threshold = index.show.settings.mibThreshold
        let intensity = index.intensityKeys(fixtureID)
        guard !intensity.isEmpty else { return false }
        let current = intensity.map { finalLevels[$0] ?? 0 }.max() ?? 0
        let target = intensity.map { assert[$0] ?? 0 }.max() ?? 0
        guard current > threshold, target > threshold else { return false }
        let slots = index.slotsByFixture[fixtureID] ?? []
        for slot in slots where slot.kind != .intensity {
            guard let targetValue = assert[slot.key] else { continue }
            let currentValue = finalLevels[slot.key] ?? slot.defaultValue
            if !nearlyEqual(targetValue, currentValue) && cells[slot.key]?.overridesTiming != true {
                return true
            }
        }
        return false
    }

    private static func blocked(
        _ key: FixtureAttribute,
        playback: Playback,
        mySerial: Int,
        others: [FixtureAttribute: OtherClaim]
    ) -> Bool {
        guard let other = others[key] else { return false }
        if other.priority > playback.priority { return true }
        if other.priority == playback.priority && other.serial > mySerial { return true }
        return false
    }

    private static func program(
        key: FixtureAttribute,
        target: Double?,
        releasing: Bool,
        cue: Cue,
        cell: CueCell?,
        index: ShowIndex,
        fromLevels: [FixtureAttribute: Double],
        mib: Bool,
        waitForMIB: Bool,
        bwm: Bool
    ) -> AttrProgram {
        let from = fromLevels[key] ?? index.defaults[key] ?? 0
        let snap = !index.isFadeable(key)
        let intensity = index.isIntensity(key)
        let settings = index.show.settings
        let baseDelay = cell?.delay ?? cue.delay

        if releasing {
            let duration = intensity
                ? (cell?.downFade ?? cell?.fade ?? cue.fadeOut)
                : (cell?.fade ?? cue.fadeIn)
            return AttrProgram(from: from, to: nil, snap: false, start: baseDelay, duration: duration, releasing: true, bwm: nil)
        }

        let to = clamp01(target ?? from)

        if bwm && cell?.overridesTiming != true {
            let dimDown = cue.fadeOut
            let move = snap && !intensity ? 0 : cue.fadeIn
            if intensity {
                let shape = BWMShape(initial: from, final: to, delay: baseDelay, dimDown: dimDown, hold: move, dimUp: cue.fadeIn)
                return AttrProgram(from: from, to: to, snap: false, start: baseDelay, duration: shape.total - baseDelay, releasing: false, bwm: shape)
            }
            let start = baseDelay + dimDown
            if snap {
                return AttrProgram(from: from, to: to, snap: true, start: start, duration: 0, releasing: false, bwm: nil)
            }
            return AttrProgram(from: from, to: to, snap: false, start: start, duration: move, releasing: false, bwm: nil)
        }

        if mib && cell?.overridesTiming != true {
            let start = baseDelay + settings.mibDelay
            if snap {
                return AttrProgram(from: from, to: to, snap: true, start: start, duration: 0, releasing: false, bwm: nil)
            }
            return AttrProgram(from: from, to: to, snap: false, start: start, duration: settings.mibFade, releasing: false, bwm: nil)
        }

        if waitForMIB && cell?.overridesTiming != true {
            let start = baseDelay + settings.mibDelay + settings.mibFade
            let duration = to < from - 0.000_001 ? (cell?.downFade ?? cue.fadeOut) : (cell?.fade ?? cue.fadeIn)
            return AttrProgram(from: from, to: to, snap: false, start: start, duration: duration, releasing: false, bwm: nil)
        }

        if snap {
            let start = baseDelay + cue.snapDelay
            return AttrProgram(from: from, to: to, snap: true, start: start, duration: 0, releasing: false, bwm: nil)
        }
        let goingDown = intensity && to < from - 0.000_001
        let duration: Double
        if goingDown {
            duration = cell?.downFade ?? cell?.fade ?? cue.fadeOut
        } else {
            duration = cell?.fade ?? cue.fadeIn
        }
        return AttrProgram(from: from, to: to, snap: false, start: baseDelay, duration: duration, releasing: false, bwm: nil)
    }
}
