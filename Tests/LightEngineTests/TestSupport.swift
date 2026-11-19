import XCTest
@testable import LightEngine

func near(
    _ value: Double?,
    _ expected: Double,
    accuracy: Double = 0.001,
    file: StaticString = #filePath,
    line: UInt = #line
) {
    XCTAssertNotNil(value, "missing value", file: file, line: line)
    XCTAssertEqual(value ?? -999, expected, accuracy: accuracy, file: file, line: line)
}

func genericType() -> FixtureType {
    FixtureType(id: "gen", name: "Generic", modes: [
        FixtureMode(id: "std", name: "Standard", channels: [
            ChannelDef(attribute: "dimmer", kind: .intensity, fadeable: true),
            ChannelDef(attribute: "red", kind: .color, fadeable: true),
            ChannelDef(attribute: "green", kind: .color, fadeable: true),
            ChannelDef(attribute: "blue", kind: .color, fadeable: true),
            ChannelDef(attribute: "pan", kind: .position, resolution: .bit16, fadeable: true),
            ChannelDef(attribute: "gobo", kind: .gobo, fadeable: false),
            ChannelDef(attribute: "blackoutMode", kind: .control, fadeable: false),
        ]),
    ])
}

func testEngine(
    settings: ShowSettings = ShowSettings(),
    fixtures: [Fixture]? = nil,
    cues: [Cue],
    playbacks: [Playback],
    midi: [MIDIBinding] = []
) throws -> Engine {
    let patched = fixtures ?? [
        Fixture(id: "fw", name: "Front", typeID: "gen", modeID: "std", universe: 1, address: 1),
        Fixture(id: "sp", name: "Special", typeID: "gen", modeID: "std", universe: 1, address: 20),
        Fixture(id: "mh", name: "Mover", typeID: "gen", modeID: "std", universe: 2, address: 1),
    ]
    let show = Show(
        name: "Test",
        settings: settings,
        fixtureTypes: [genericType()],
        fixtures: patched,
        groups: [
            Group(id: "front", name: "Front", fixtureIDs: ["fw"]),
            Group(id: "specials", name: "Specials", fixtureIDs: ["sp"]),
            Group(id: "movers", name: "Movers", fixtureIDs: ["mh"]),
        ],
        cues: cues,
        playbacks: playbacks,
        pages: [Page(id: 1, name: "Main", playbackIDs: playbacks.map(\.id))],
        midi: midi
    )
    return try Engine(show: show)
}

func packageRoot(file: String = #filePath) -> URL {
    URL(fileURLWithPath: file)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
}
