import XCTest
@testable import LightEngine

final class GroupTests: XCTestCase {
    func testOrderGridNestingAndOldJSON() throws {
        let child = Group(id: "pixels", name: "Pixels", fixtureIDs: ["a", "b", "c", "d"], grid: GroupGrid(columns: 2, rows: 2))
        let parent = Group(id: "rig", name: "Rig", fixtureIDs: ["master"], color: "ff8800", childGroupIDs: ["pixels"])
        let groups = ["pixels": child, "rig": parent]
        XCTAssertEqual(GroupMath.orderedMembers(parent, groups: groups), ["master", "a", "b", "c", "d"])
        XCTAssertEqual(GroupMath.grid(child).map { "\($0.column),\($0.row)" }, ["0,0", "1,0", "0,1", "1,1"])
        let data = #"{"id":"front","name":"Front","fixtures":["fw"]}"#.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(Group.self, from: data)
        XCTAssertEqual(decoded.fixtureIDs, ["fw"])
        XCTAssertEqual(decoded.color, "66aaee")
        XCTAssertTrue(decoded.childGroupIDs.isEmpty)
    }

    func testFanRelativeAndPhaseShapes() {
        let members = ["a", "b", "c"]
        let fan = GroupMath.adjust(members: members, change: .fan(from: 0, to: 1), current: [:])
        XCTAssertEqual(fan["a"], 0)
        XCTAssertEqual(fan["b"] ?? 0, 0.5, accuracy: 0.001)
        XCTAssertEqual(fan["c"], 1)
        let bumped = GroupMath.adjust(members: ["a"], change: .relative(0.1), current: ["a": 0.2])
        XCTAssertEqual(bumped["a"] ?? 0, 0.3, accuracy: 0.001)
        let wings = GroupMath.phaseOffsets(count: 4, phase: 0, spread: 1, direction: 1, wings: 2, blocks: 1, groupsOf: 1)
        XCTAssertEqual(wings, [0, 1, 1, 0])
        let blocks = GroupMath.phaseOffsets(count: 4, phase: 0, spread: 1, direction: 1, wings: 1, blocks: 2, groupsOf: 1)
        XCTAssertEqual(blocks, [0, 1, 0, 1])
        let pairs = GroupMath.phaseOffsets(count: 4, phase: 0, spread: 1, direction: 1, wings: 1, blocks: 1, groupsOf: 2)
        XCTAssertEqual(pairs, [0, 0, 1, 1])
        let backward = GroupMath.phaseOffsets(count: 3, phase: 0, spread: 1, direction: -1, wings: 1, blocks: 1, groupsOf: 1)
        XCTAssertEqual(backward, [2, 1, 0])
    }

    func testNestedGroupInACueAndProgrammerFan() throws {
        let type = FixtureType(id: "t", name: "T", modes: [
            FixtureMode(id: "m", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let show = Show(
            name: "Groups",
            fixtureTypes: [type],
            fixtures: [
                Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1),
                Fixture(id: "b", typeID: "t", modeID: "m", universe: 1, address: 2),
                Fixture(id: "c", typeID: "t", modeID: "m", universe: 1, address: 3),
            ],
            groups: [
                Group(id: "pair", name: "Pair", fixtureIDs: ["b", "c"]),
                Group(id: "all", name: "All", fixtureIDs: ["a"], childGroupIDs: ["pair"]),
            ],
            cues: [
                Cue(id: "look", fadeIn: 0, groupValues: ["all": ["dimmer": CueCell(value: 1)]]),
                Cue(id: "caller", fadeIn: 0, links: [
                    LinkedAction(id: "open", playbackID: "go", cueID: "look", verb: .activate),
                ]),
            ],
            playbacks: [
                Playback(id: "go", priority: 10, cueIDs: ["look"], moveInBlack: false),
                Playback(id: "caller", priority: 5, cueIDs: ["caller"], moveInBlack: false),
            ]
        )
        let engine = try Engine(show: show)
        XCTAssertEqual(engine.fixtures(inGroup: "all"), ["a", "b", "c"])
        try engine.go("caller")
        XCTAssertEqual(engine.value(fixture: "c", attribute: "dimmer") ?? 0, 1, accuracy: 0.001)
        try engine.adjustGroup("pair", attribute: "dimmer", change: .fan(from: 0.25, to: 0.75))
        XCTAssertEqual(engine.value(fixture: "b", attribute: "dimmer") ?? 0, 0.25, accuracy: 0.001)
        XCTAssertEqual(engine.value(fixture: "c", attribute: "dimmer") ?? 0, 0.75, accuracy: 0.001)
        var repatched = show
        repatched.fixtureTypes.append(FixtureType(id: "copy", name: "Copy", modes: [
            FixtureMode(id: "m", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ]))
        repatched.fixtures[1].address = 40
        repatched.fixtures[1].typeID = "copy"
        XCTAssertEqual(repatched.groups[0].fixtureIDs, ["b", "c"])
        XCTAssertEqual(repatched.groups[1].childGroupIDs, ["pair"])
        XCTAssertNoThrow(try ShowIndex(repatched))
        let kept = GroupMath.keepingExisting(repatched.groups[0], fixtureIDs: Set(repatched.fixtures.map(\.id)))
        XCTAssertEqual(kept.fixtureIDs, ["b", "c"])
    }

    func testGroupEffectUsesWingsAndSurvivesJSON() throws {
        let fixtures = [
            Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1),
            Fixture(id: "b", typeID: "t", modeID: "m", universe: 1, address: 2),
            Fixture(id: "c", typeID: "t", modeID: "m", universe: 1, address: 3),
            Fixture(id: "d", typeID: "t", modeID: "m", universe: 1, address: 4),
        ]
        let group = Group(id: "bar", fixtureIDs: fixtures.map(\.id))
        let effect = CueEffect(id: "fx", kind: .dimmerSine, speedHz: 0, fan: 0.25, groupIDs: ["bar"], wings: 2)
        let values = EffectSampler.values(effect, fixtures: fixtures, modes: [:], groups: [group], time: 0)
        let first = values[FixtureAttribute(fixture: "a", attribute: "dimmer")] ?? -1
        let second = values[FixtureAttribute(fixture: "b", attribute: "dimmer")] ?? -1
        let last = values[FixtureAttribute(fixture: "d", attribute: "dimmer")] ?? -1
        XCTAssertEqual(first, last, accuracy: 0.001)
        XCTAssertGreaterThan(abs(first - second), 0.05)
        let data = try JSONEncoder().encode(effect)
        let again = try JSONDecoder().decode(CueEffect.self, from: data)
        XCTAssertEqual(again.groupIDs, ["bar"])
        XCTAssertEqual(again.wings, 2)
        let legacy = try JSONDecoder().decode(CueEffect.self, from: #"{"id":"old","kind":"dimmerSine"}"#.data(using: .utf8)!)
        XCTAssertEqual(legacy.wings, 1)
        XCTAssertTrue(legacy.groupIDs.isEmpty)
    }

    func testSelfNestingIsRejected() {
        let groups = [
            Group(id: "a", fixtureIDs: [], childGroupIDs: ["b"]),
            Group(id: "b", fixtureIDs: [], childGroupIDs: ["a"]),
        ]
        let show = Show(
            name: "Loop",
            fixtureTypes: [],
            fixtures: [],
            groups: groups,
            cues: [],
            playbacks: []
        )
        XCTAssertThrowsError(try ShowIndex(show))
    }
}
