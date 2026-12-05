import Foundation

/// Scales and offsets applied to a cue or a live frame while it runs.
public struct LookModifier: Codable, Equatable {
    public var dimmerScale: Double
    public var hueShift: Double
    public var fadeScale: Double
    public var panOffset: Double
    public var tiltOffset: Double
    public var beatMultiplier: Double

    public init(
        dimmerScale: Double = 1,
        hueShift: Double = 0,
        fadeScale: Double = 1,
        panOffset: Double = 0,
        tiltOffset: Double = 0,
        beatMultiplier: Double = 1
    ) {
        self.dimmerScale = dimmerScale
        self.hueShift = hueShift
        self.fadeScale = fadeScale
        self.panOffset = panOffset
        self.tiltOffset = tiltOffset
        self.beatMultiplier = beatMultiplier
    }

    public static let identity = LookModifier()
}

public enum StoreMode: String, Codable, Equatable {
    /// Replace the cue's fixture values with the programmer.
    case store
    /// Overwrite attributes the programmer is touching.
    case update
    /// Add programmer attributes the cue does not have yet.
    case merge
}

public struct TrackingCell: Equatable {
    public var cueID: String
    public var fixture: String
    public var attribute: String
    public var value: Double
    public var tracked: Bool
}

public enum SequenceTiming: String, Codable, Equatable {
    case manual, seconds, beats
}

public struct SequenceStep: Codable, Equatable {
    public var presetID: String
    public var hold: Double
    public var fade: Double

    public init(presetID: String, hold: Double = 1, fade: Double = 0) {
        self.presetID = presetID
        self.hold = hold
        self.fade = fade
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        presetID = try container.decode(String.self, forKey: .presetID)
        hold = try container.decodeIfPresent(Double.self, forKey: .hold) ?? 1
        fade = try container.decodeIfPresent(Double.self, forKey: .fade) ?? 0
    }
    
    private enum CodingKeys: String, CodingKey {
        case presetID, hold, fade
    }
}

public struct Sequence: Codable, Equatable, Identifiable {
    public var id: String
    public var name: String
    public var steps: [SequenceStep]
    public var timing: SequenceTiming
    public var exclusiveGroup: String?
    public var repeatCount: Int?
    public var freezeOnCompletion: Bool
    public var backwards: Bool
    public var autoreverse: Bool
    public var speedRate: Double

    public init(id: String, name: String? = nil, steps: [SequenceStep], timing: SequenceTiming = .manual, exclusiveGroup: String? = nil, repeatCount: Int? = nil, freezeOnCompletion: Bool = false, backwards: Bool = false, autoreverse: Bool = false, speedRate: Double = 1) {
        self.id = id
        self.name = name ?? id
        self.steps = steps
        self.timing = timing
        self.exclusiveGroup = exclusiveGroup
        self.repeatCount = repeatCount
        self.freezeOnCompletion = freezeOnCompletion
        self.backwards = backwards
        self.autoreverse = autoreverse
        self.speedRate = speedRate
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? id
        steps = try container.decodeIfPresent([SequenceStep].self, forKey: .steps) ?? []
        timing = try container.decodeIfPresent(SequenceTiming.self, forKey: .timing) ?? .manual
        exclusiveGroup = try container.decodeIfPresent(String.self, forKey: .exclusiveGroup)
        repeatCount = try container.decodeIfPresent(Int.self, forKey: .repeatCount)
        freezeOnCompletion = try container.decodeIfPresent(Bool.self, forKey: .freezeOnCompletion) ?? false
        backwards = try container.decodeIfPresent(Bool.self, forKey: .backwards) ?? false
        autoreverse = try container.decodeIfPresent(Bool.self, forKey: .autoreverse) ?? false
        speedRate = try container.decodeIfPresent(Double.self, forKey: .speedRate) ?? 1
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, name, steps, timing, exclusiveGroup, repeatCount, freezeOnCompletion, backwards, autoreverse, speedRate
    }
}

public struct LiveFrame: Codable, Equatable, Identifiable {
    public var id: String
    public var title: String
    public var kind: String
    public var playbackID: String?
    public var radioGroup: String?
    public var alwaysOneActive: Bool
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double
    public var color: String
    public var hotkey: String?
    public var section: String?
    /// Lightkey priority. Higher wins. The page and frame are applied separately.
    public var priority: Int
    /// Stays on screen and keeps outputting when the live page changes.
    public var pinned: Bool
    /// Group-master level, 0...1. Used when kind is "groupMaster" only as a fallback.
    public var level: Double
    /// Group whose intensity this fader scales. Set when kind is "groupMaster".
    public var groupID: String?

    public init(
        id: String,
        title: String,
        kind: String = "button",
        playbackID: String? = nil,
        radioGroup: String? = nil,
        alwaysOneActive: Bool = false,
        x: Double = 0,
        y: Double = 0,
        width: Double = 120,
        height: Double = 36,
        color: String = "3a4a68",
        hotkey: String? = nil,
        section: String? = nil,
        priority: Int = 5,
        pinned: Bool = false,
        level: Double = 1,
        groupID: String? = nil
    ) {
        self.id = id
        self.title = title
        self.kind = kind
        self.playbackID = playbackID
        self.radioGroup = radioGroup
        self.alwaysOneActive = alwaysOneActive
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.color = color
        self.hotkey = hotkey
        self.section = section
        self.priority = priority
        self.pinned = pinned
        self.level = level
        self.groupID = groupID
    }

    private enum CodingKeys: String, CodingKey {
        case id, title, kind, playbackID, radioGroup, alwaysOneActive
        case x, y, width, height, color, hotkey, section, priority, pinned, level, groupID
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? id
        kind = try c.decodeIfPresent(String.self, forKey: .kind) ?? "button"
        playbackID = try c.decodeIfPresent(String.self, forKey: .playbackID)
        radioGroup = try c.decodeIfPresent(String.self, forKey: .radioGroup)
        alwaysOneActive = try c.decodeIfPresent(Bool.self, forKey: .alwaysOneActive) ?? false
        x = try c.decodeIfPresent(Double.self, forKey: .x) ?? 0
        y = try c.decodeIfPresent(Double.self, forKey: .y) ?? 0
        width = try c.decodeIfPresent(Double.self, forKey: .width) ?? 120
        height = try c.decodeIfPresent(Double.self, forKey: .height) ?? 36
        color = try c.decodeIfPresent(String.self, forKey: .color) ?? "3a4a68"
        hotkey = try c.decodeIfPresent(String.self, forKey: .hotkey)
        section = try c.decodeIfPresent(String.self, forKey: .section)
        priority = try c.decodeIfPresent(Int.self, forKey: .priority) ?? 5
        pinned = try c.decodeIfPresent(Bool.self, forKey: .pinned) ?? false
        level = try c.decodeIfPresent(Double.self, forKey: .level) ?? 1
        groupID = try c.decodeIfPresent(String.self, forKey: .groupID)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encode(kind, forKey: .kind)
        try c.encodeIfPresent(playbackID, forKey: .playbackID)
        try c.encodeIfPresent(radioGroup, forKey: .radioGroup)
        try c.encode(alwaysOneActive, forKey: .alwaysOneActive)
        try c.encode(x, forKey: .x)
        try c.encode(y, forKey: .y)
        try c.encode(width, forKey: .width)
        try c.encode(height, forKey: .height)
        try c.encode(color, forKey: .color)
        try c.encodeIfPresent(hotkey, forKey: .hotkey)
        try c.encodeIfPresent(section, forKey: .section)
        try c.encode(priority, forKey: .priority)
        try c.encode(pinned, forKey: .pinned)
        try c.encode(level, forKey: .level)
        try c.encodeIfPresent(groupID, forKey: .groupID)
    }
}

public struct UniverseOutput: Codable, Equatable {
    public var universe: Int
    public var sacnPriority: Int
    public var refreshHz: Double

    public init(universe: Int, sacnPriority: Int = 100, refreshHz: Double = 44) {
        self.universe = universe
        self.sacnPriority = min(200, max(0, sacnPriority))
        self.refreshHz = refreshHz
    }
}

public struct ControlLogLine: Equatable {
    public var time: Double
    public var text: String
}

public enum MIDIVoice: Equatable {
    case note(channel: Int, note: Int, velocity: Int, on: Bool)
    case control(channel: Int, controller: Int, value: Int)
    case program(channel: Int, program: Int)
    case pitch(channel: Int, value: Int)
    case clock, start, stop
}

public enum ConsoleParity {
    public static func apply(_ modifier: LookModifier, attribute: String, value: Double) -> Double {
        switch attribute {
        case "dimmer", "intensity":
            return clamp(value * modifier.dimmerScale)
        case "pan":
            return clamp(value + modifier.panOffset)
        case "tilt":
            return clamp(value + modifier.tiltOffset)
        case "red", "green", "blue":
            return value
        default:
            return clamp(value)
        }
    }

    /// Rotate RGB by `turns` (1 is a full circle) and return the named channel.
    public static func shiftHue(red: Double, green: Double, blue: Double, turns: Double, channel: String) -> Double {
        let shifted = rotate(red: red, green: green, blue: blue, turns: turns)
        switch channel {
        case "red": return shifted.0
        case "green": return shifted.1
        default: return shifted.2
        }
    }

    public static func write(_ cue: Cue, mode: StoreMode, programmer: [String: [String: Double]]) -> Cue {
        var copy = cue
        switch mode {
        case .store:
            var values: [String: [String: CueCell]] = [:]
            for (fixture, attributes) in programmer {
                values[fixture] = attributes.mapValues { CueCell(value: $0) }
            }
            copy.fixtureValues = values
        case .update:
            for (fixture, attributes) in programmer {
                for (attribute, value) in attributes {
                    copy.fixtureValues[fixture, default: [:]][attribute] = CueCell(value: value)
                }
            }
        case .merge:
            for (fixture, attributes) in programmer {
                for (attribute, value) in attributes where copy.fixtureValues[fixture]?[attribute] == nil {
                    copy.fixtureValues[fixture, default: [:]][attribute] = CueCell(value: value)
                }
            }
        }
        return copy
    }

    public static func tracking(cues: [Cue]) -> [TrackingCell] {
        var carried: [String: Double] = [:]
        var cells: [TrackingCell] = []
        for cue in cues {
            var seen: Set<String> = []
            if cue.cueOnly { carried.removeAll() }
            for (fixture, attributes) in cue.fixtureValues {
                for (attribute, cell) in attributes where !cell.release {
                    let key = "\(fixture).\(attribute)"
                    seen.insert(key)
                    carried[key] = cell.value
                    cells.append(TrackingCell(cueID: cue.id, fixture: fixture, attribute: attribute, value: cell.value, tracked: false))
                }
            }
            if !cue.cueOnly {
                for (key, value) in carried where !seen.contains(key) {
                    let parts = key.split(separator: ".", maxSplits: 1).map(String.init)
                    guard parts.count == 2 else { continue }
                    cells.append(TrackingCell(cueID: cue.id, fixture: parts[0], attribute: parts[1], value: value, tracked: true))
                }
            }
        }
        return cells
    }

    public static func matching(
        _ fixtures: [Fixture],
        typeID: String? = nil,
        name: String? = nil,
        near point: (x: Double, y: Double, z: Double)? = nil,
        radius: Double = 0
    ) -> [String] {
        fixtures.filter { fixture in
            if let typeID, fixture.typeID != typeID { return false }
            if let name, !fixture.name.localizedCaseInsensitiveContains(name) { return false }
            if let point {
                let dx = (fixture.xMM ?? 0) - point.x
                let dy = (fixture.yMM ?? 0) - point.y
                let dz = (fixture.zMM ?? 0) - point.z
                if sqrt(dx * dx + dy * dy + dz * dz) > radius { return false }
            }
            return true
        }.map(\.id)
    }

    public static func sacnPriority(universe: Int, settings: ShowSettings, outputs: [UniverseOutput]) -> UInt8 {
        let specific = outputs.first { $0.universe == universe }?.sacnPriority ?? settings.sacnPriority
        return UInt8(min(200, max(0, specific)))
    }

    public static func fourteenBit(msb: Int, lsb: Int) -> Int {
        (min(127, max(0, msb)) << 7) | min(127, max(0, lsb))
    }

    /// Relative jog. 1...63 moves forward, 65...127 moves backward.
    public static func jog(value: Int) -> Int {
        if value == 0 || value == 64 { return 0 }
        if value < 64 { return value }
        return value - 128
    }

    public static func parseMIDI(_ bytes: [UInt8]) -> [MIDIVoice] {
        var voices: [MIDIVoice] = []
        var index = 0
        var status: UInt8 = 0
        while index < bytes.count {
            let byte = bytes[index]
            if byte >= 0xF8 {
                switch byte {
                case 0xF8: voices.append(.clock)
                case 0xFA: voices.append(.start)
                case 0xFC: voices.append(.stop)
                default: break
                }
                index += 1
                continue
            }
            if byte & 0x80 != 0 {
                status = byte
                index += 1
            }
            let kind = status & 0xF0
            let channel = Int(status & 0x0F) + 1
            switch kind {
            case 0x80, 0x90:
                guard index + 1 < bytes.count else { return voices }
                let note = Int(bytes[index])
                let velocity = Int(bytes[index + 1])
                index += 2
                let on = kind == 0x90 && velocity > 0
                voices.append(.note(channel: channel, note: note, velocity: velocity, on: on))
            case 0xB0:
                guard index + 1 < bytes.count else { return voices }
                voices.append(.control(channel: channel, controller: Int(bytes[index]), value: Int(bytes[index + 1])))
                index += 2
            case 0xC0:
                guard index < bytes.count else { return voices }
                voices.append(.program(channel: channel, program: Int(bytes[index])))
                index += 1
            case 0xE0:
                guard index + 1 < bytes.count else { return voices }
                let value = fourteenBit(msb: Int(bytes[index + 1]), lsb: Int(bytes[index]))
                voices.append(.pitch(channel: channel, value: value))
                index += 2
            default:
                index += 1
            }
        }
        return voices
    }

    private static func rotate(red: Double, green: Double, blue: Double, turns: Double) -> (Double, Double, Double) {
        let angle = turns * 2 * Double.pi
        let cosA = cos(angle)
        let sinA = sin(angle)
        let matrix: [(Double, Double, Double)] = [
            (0.213 + cosA * 0.787 - sinA * 0.213, 0.715 - cosA * 0.715 - sinA * 0.715, 0.072 - cosA * 0.072 + sinA * 0.928),
            (0.213 - cosA * 0.213 + sinA * 0.143, 0.715 + cosA * 0.285 + sinA * 0.140, 0.072 - cosA * 0.072 - sinA * 0.283),
            (0.213 - cosA * 0.213 - sinA * 0.787, 0.715 - cosA * 0.715 + sinA * 0.715, 0.072 + cosA * 0.928 + sinA * 0.072),
        ]
        func dot(_ row: (Double, Double, Double)) -> Double {
            clamp(row.0 * red + row.1 * green + row.2 * blue)
        }
        return (dot(matrix[0]), dot(matrix[1]), dot(matrix[2]))
    }

    private static func clamp(_ value: Double) -> Double { min(1, max(0, value)) }
}

public struct TapTempo {
    public private(set) var bpm: Double
    private var taps: [Double] = []

    public init(bpm: Double = 120) {
        self.bpm = bpm
    }

    public mutating func tap(at time: Double) -> Double {
        if let last = taps.last, time - last > 2 { taps.removeAll() }
        taps.append(time)
        if taps.count > 5 { taps.removeFirst() }
        guard taps.count >= 2 else { return bpm }
        let intervals = zip(taps, taps.dropFirst()).map { $1 - $0 }
        let average = intervals.reduce(0, +) / Double(intervals.count)
        if average > 0.05 { bpm = min(300, max(20, 60 / average)) }
        return bpm
    }
}

public struct SequencePlayer: Equatable {
    public var index: Int
    public var nextAt: Double
    public var startedAt: Double

    public init(index: Int = 0, nextAt: Double = 0, startedAt: Double = 0) {
        self.index = index
        self.nextAt = nextAt
        self.startedAt = startedAt
    }

    /// Returns the preset to recall when a step is due. Manual timing never auto-advances.
    public mutating func due(sequence: Sequence, now: Double, bpm: Double) -> String? {
        guard sequence.timing != .manual, sequence.steps.indices.contains(index) else { return nil }
        guard now + 0.000_1 >= nextAt else { return nil }
        let step = sequence.steps[index]
        let seconds = sequence.timing == .beats ? step.hold * 60 / max(bpm, 1) : step.hold
        index = sequence.steps.isEmpty ? 0 : (index + 1) % sequence.steps.count
        nextAt = now + max(0.05, seconds)
        return sequence.steps[index].presetID
    }
}
