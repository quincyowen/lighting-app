import Foundation

/// Direction of a beam on the stage plan, in the same 0...1 space as fixture positions.
/// Positive x points stage right. Positive y points downstage.
public struct BeamAim: Codable, Equatable {
    public var dx: Double
    public var dy: Double

    public init(dx: Double, dy: Double) {
        self.dx = dx
        self.dy = dy
    }

    /// Pan 0 is stage left, 0.5 is straight downstage, and 1 is stage right.
    /// Tilt 0 is a short beam and 1 reaches toward the floor. A fixture that cannot move gets a short downstage stub.
    public static func aim(pan: Double, tilt: Double, mover: Bool) -> BeamAim {
        if !mover { return BeamAim(dx: 0, dy: 0.12) }
        let tiltClamped = min(1, max(0, tilt))
        let panClamped = min(1, max(0, pan))
        let reach = 0.08 + 0.22 * tiltClamped
        return BeamAim(dx: (panClamped - 0.5) * 2 * reach, dy: reach)
    }
}

/// One fixture as the console should draw it after a render.
public struct FixtureRender: Codable, Equatable, Identifiable {
    public var id: String
    public var name: String
    public var stageX: Double
    public var stageY: Double
    public var red: Double
    public var green: Double
    public var blue: Double
    public var dimmer: Double
    public var pan: Double
    public var tilt: Double
    public var mover: Bool
    public var owner: String?
    public var beam: BeamAim
    /// Zoom channel, 0...1. Zero when the mode has no zoom.
    public var zoom: Double
    /// Gobo channel, 0...1. Zero when the mode has no gobo. The 3D stage narrows the beam with this.
    public var gobo: Double

    public init(
        id: String,
        name: String,
        stageX: Double,
        stageY: Double,
        red: Double,
        green: Double,
        blue: Double,
        dimmer: Double,
        pan: Double,
        tilt: Double,
        mover: Bool,
        owner: String?,
        beam: BeamAim,
        zoom: Double = 0,
        gobo: Double = 0
    ) {
        self.id = id
        self.name = name
        self.stageX = stageX
        self.stageY = stageY
        self.red = red
        self.green = green
        self.blue = blue
        self.dimmer = dimmer
        self.pan = pan
        self.tilt = tilt
        self.mover = mover
        self.owner = owner
        self.beam = beam
        self.zoom = zoom
        self.gobo = gobo
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, stageX, stageY, red, green, blue, dimmer, pan, tilt, mover, owner, beam, zoom, gobo
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? id
        stageX = try c.decodeIfPresent(Double.self, forKey: .stageX) ?? 0
        stageY = try c.decodeIfPresent(Double.self, forKey: .stageY) ?? 0
        red = try c.decodeIfPresent(Double.self, forKey: .red) ?? 1
        green = try c.decodeIfPresent(Double.self, forKey: .green) ?? 1
        blue = try c.decodeIfPresent(Double.self, forKey: .blue) ?? 1
        dimmer = try c.decodeIfPresent(Double.self, forKey: .dimmer) ?? 0
        pan = try c.decodeIfPresent(Double.self, forKey: .pan) ?? 0.5
        tilt = try c.decodeIfPresent(Double.self, forKey: .tilt) ?? 0.5
        mover = try c.decodeIfPresent(Bool.self, forKey: .mover) ?? false
        owner = try c.decodeIfPresent(String.self, forKey: .owner)
        beam = try c.decodeIfPresent(BeamAim.self, forKey: .beam) ?? BeamAim.aim(pan: pan, tilt: tilt, mover: mover)
        zoom = try c.decodeIfPresent(Double.self, forKey: .zoom) ?? 0
        gobo = try c.decodeIfPresent(Double.self, forKey: .gobo) ?? 0
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(stageX, forKey: .stageX)
        try c.encode(stageY, forKey: .stageY)
        try c.encode(red, forKey: .red)
        try c.encode(green, forKey: .green)
        try c.encode(blue, forKey: .blue)
        try c.encode(dimmer, forKey: .dimmer)
        try c.encode(pan, forKey: .pan)
        try c.encode(tilt, forKey: .tilt)
        try c.encode(mover, forKey: .mover)
        try c.encodeIfPresent(owner, forKey: .owner)
        try c.encode(beam, forKey: .beam)
        try c.encode(zoom, forKey: .zoom)
        try c.encode(gobo, forKey: .gobo)
    }
}

/// The levels and DMX buffers from one `render()`. The stage view and the channel monitor read this.
public struct RenderedFrame: Codable, Equatable {
    public var time: Double
    public var grandMaster: Double
    public var blackout: Bool
    /// Show universes, each exactly 512 slots. This is the buffer before a node port map.
    public var universes: [Int: [UInt8]]
    public var fixtures: [FixtureRender]

    public init(
        time: Double,
        grandMaster: Double,
        blackout: Bool,
        universes: [Int: [UInt8]],
        fixtures: [FixtureRender]
    ) {
        self.time = time
        self.grandMaster = grandMaster
        self.blackout = blackout
        self.universes = universes
        self.fixtures = fixtures
    }

    public static let empty = RenderedFrame(time: 0, grandMaster: 1, blackout: false, universes: [:], fixtures: [])

    public static func normalize(_ slots: [UInt8]) -> [UInt8] {
        if slots.count == 512 { return slots }
        if slots.count > 512 { return Array(slots.prefix(512)) }
        return slots + Array(repeating: 0, count: 512 - slots.count)
    }

    public static func capture(
        show: Show,
        time: Double,
        grandMaster: Double,
        blackout: Bool,
        levels: [FixtureAttribute: Double],
        owners: [FixtureAttribute: String],
        universes: [Int: [UInt8]]
    ) -> RenderedFrame {
        let room = show.scene?.room ?? .default
        let count = show.fixtures.count
        var buffers: [Int: [UInt8]] = [:]
        for (universe, slots) in universes {
            buffers[universe] = normalize(slots)
        }
        var fixtures: [FixtureRender] = []
        for (index, fixture) in show.fixtures.enumerated() {
            if buffers[fixture.universe] == nil {
                buffers[fixture.universe] = normalize([])
            }
            let channels = channels(of: fixture, in: show)
            let colorChannels = channels.filter { $0.kind == .color }
            let redChannel = named(colorChannels, ["red"])
            let greenChannel = named(colorChannels, ["green"])
            let blueChannel = named(colorChannels, ["blue"])
            let whiteChannel = named(colorChannels, ["white"])
            let tungsten = colorChannels.isEmpty
            var red = tungsten ? 1.0 : value(levels, fixture, redChannel)
            var green = tungsten ? 0.78 : value(levels, fixture, greenChannel)
            var blue = tungsten ? 0.35 : value(levels, fixture, blueChannel)
            if whiteChannel != nil {
                let white = value(levels, fixture, whiteChannel)
                red = min(1, red + white)
                green = min(1, green + white)
                blue = min(1, blue + white)
            }
            let dimmerChannel = named(channels.filter { $0.kind == .intensity }, ["dimmer", "intensity"])
                ?? channels.first { $0.kind == .intensity }
            let dimmer = value(levels, fixture, dimmerChannel)
            let panChannel = named(channels, ["pan"])
            let tiltChannel = named(channels, ["tilt"])
            let zoomChannel = named(channels, ["zoom"])
            let goboChannel = named(channels, ["gobo"])
            let mover = panChannel != nil && tiltChannel != nil
            let pan = panChannel == nil ? 0.5 : value(levels, fixture, panChannel, fallback: 0.5)
            let tilt = tiltChannel == nil ? 0.5 : value(levels, fixture, tiltChannel, fallback: 0.5)
            let zoom = zoomChannel == nil ? 0 : value(levels, fixture, zoomChannel)
            let gobo = goboChannel == nil ? 0 : value(levels, fixture, goboChannel)
            let ownerAttribute = dimmerChannel?.attribute ?? channels.first?.attribute
            let owner = ownerAttribute.flatMap { owners[FixtureAttribute(fixture: fixture.id, attribute: $0)] }
            let spot = StagePlacement.point(of: fixture, index: index, count: count, room: room)
            fixtures.append(FixtureRender(
                id: fixture.id,
                name: fixture.name,
                stageX: spot.x,
                stageY: spot.y,
                red: red,
                green: green,
                blue: blue,
                dimmer: dimmer,
                pan: pan,
                tilt: tilt,
                mover: mover,
                owner: owner,
                beam: BeamAim.aim(pan: pan, tilt: tilt, mover: mover),
                zoom: zoom,
                gobo: gobo
            ))
        }
        return RenderedFrame(
            time: time,
            grandMaster: grandMaster,
            blackout: blackout,
            universes: buffers,
            fixtures: fixtures
        )
    }

    private static func channels(of fixture: Fixture, in show: Show) -> [ChannelDef] {
        guard let type = show.fixtureTypes.first(where: { $0.id == fixture.typeID }),
              let mode = type.modes.first(where: { $0.id == fixture.modeID }) else { return [] }
        return mode.channels.filter { !$0.gap }
    }

    private static func named(_ channels: [ChannelDef], _ names: [String]) -> ChannelDef? {
        for name in names {
            if let found = channels.first(where: { $0.attribute.compare(name, options: .caseInsensitive) == .orderedSame }) {
                return found
            }
        }
        for name in names {
            if let found = channels.first(where: { $0.attribute.lowercased().contains(name.lowercased()) }) {
                return found
            }
        }
        return nil
    }

    private static func value(
        _ levels: [FixtureAttribute: Double],
        _ fixture: Fixture,
        _ channel: ChannelDef?,
        fallback: Double = 0
    ) -> Double {
        guard let channel else { return fallback }
        let stored = levels[FixtureAttribute(fixture: fixture.id, attribute: channel.attribute)] ?? channel.defaultValue
        return min(1, max(0, stored))
    }
}
