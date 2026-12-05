import XCTest
@testable import LightEngine

/// Shared rig for the MCP lighting tool tests: two RGBW washes, two movers, one hazer, three groups, two playbacks.
enum MCPRig {
    static func show() -> Show {
        let wash = FixtureType(id: "wash", name: "RGBW Wash", modes: [FixtureMode(id: "m", name: "M", channels: [
            ChannelDef(attribute: "dimmer", kind: .intensity),
            ChannelDef(attribute: "red", kind: .color),
            ChannelDef(attribute: "green", kind: .color),
            ChannelDef(attribute: "blue", kind: .color),
            ChannelDef(attribute: "white", kind: .color),
        ])])
        let mover = FixtureType(id: "mover", name: "Spot Mover", modes: [FixtureMode(id: "m", name: "M", channels: [
            ChannelDef(attribute: "dimmer", kind: .intensity),
            ChannelDef(attribute: "pan", kind: .position),
            ChannelDef(attribute: "tilt", kind: .position),
            ChannelDef(attribute: "red", kind: .color),
            ChannelDef(attribute: "green", kind: .color),
            ChannelDef(attribute: "blue", kind: .color),
            ChannelDef(attribute: "gobo_wheel", kind: .gobo),
            ChannelDef(attribute: "gobo_rotation", kind: .gobo),
        ])])
        let haze = FixtureType(id: "haze", name: "Generic haze", modes: [FixtureMode(id: "2ch", name: "2 channel", channels: [
            ChannelDef(attribute: "dimmer", kind: .intensity),
            ChannelDef(attribute: "fan", kind: .control),
        ])])
        return Show(
            name: "MCP Rig",
            fixtureTypes: [wash, mover, haze],
            fixtures: [
                Fixture(id: "w1", typeID: "wash", modeID: "m", universe: 1, address: 1),
                Fixture(id: "w2", typeID: "wash", modeID: "m", universe: 1, address: 6),
                Fixture(id: "m1", typeID: "mover", modeID: "m", universe: 1, address: 11),
                Fixture(id: "m2", typeID: "mover", modeID: "m", universe: 1, address: 19),
                Fixture(id: "hz", typeID: "haze", modeID: "2ch", universe: 1, address: 27),
            ],
            groups: [
                Group(id: "washes", name: "Washes", fixtureIDs: ["w1", "w2"]),
                Group(id: "movers", name: "Movers", fixtureIDs: ["m1", "m2"]),
                Group(id: "stage", name: "Stage", fixtureIDs: [], childGroupIDs: ["washes", "movers"]),
            ],
            cues: [
                Cue(id: "c1", name: "Walk In", fadeIn: 0, fadeOut: 0, fixtureValues: ["w1": ["dimmer": CueCell(value: 0.5)]]),
                Cue(id: "c2", name: "Worship", fadeIn: 0, fadeOut: 0, fixtureValues: ["m1": ["dimmer": CueCell(value: 1)]]),
            ],
            playbacks: [
                Playback(id: "p1", name: "Walk In", priority: 5, cueIDs: ["c1"], moveInBlack: false),
                Playback(id: "p2", name: "Worship", priority: 6, cueIDs: ["c2"], moveInBlack: false),
            ],
            pages: [Page(id: 1, name: "Main", playbackIDs: ["p1", "p2"])]
        )
    }

    static func engine() throws -> Engine { try Engine(show: show()) }

    /// Programmer value for one fixture attribute, nil when the programmer does not hold it.
    static func level(_ e: Engine, _ fixture: String, _ attribute: String) -> Double? {
        e.programmerSnapshot()[fixture]?[attribute]
    }

    /// Parses a JSON object returned as tool text.
    static func object(_ text: String) -> [String: Any] {
        (try? JSONSerialization.jsonObject(with: Data(text.utf8))) as? [String: Any] ?? [:]
    }
}
