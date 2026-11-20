import XCTest
@testable import LightEngine

final class SpatialTests: XCTestCase {
    func testVenuePoseIsSharedAndBeamsMoveWithTheFixture() throws {
        let room = StageRoom(widthMM: 10_000, depthMM: 8_000, heightMM: 5_000)
        var fixture = Fixture(
            id: "bar",
            typeID: "t",
            modeID: "m",
            universe: 1,
            address: 1,
            xMM: 0,
            yMM: 0,
            zMM: 4_000,
            beams: [BeamPose(id: "beam-1", xMM: 0, yMM: 0, zMM: 4_000)]
        )
        VenueMath.write(VenuePose(xMM: 2_500, yMM: 4_000, zMM: 3_000, yaw: 90, pitch: 10, roll: -5), to: &fixture, room: room)
        XCTAssertEqual(fixture.xMM ?? 0, 2_500, accuracy: 0.1)
        XCTAssertEqual(fixture.stageX ?? 0, 0.25, accuracy: 0.001)
        XCTAssertEqual(fixture.stageY ?? 0, 0.5, accuracy: 0.001)
        XCTAssertEqual(fixture.heightMM ?? 0, 3_000, accuracy: 0.1)
        XCTAssertEqual(fixture.beams[0].xMM, 2_500, accuracy: 0.1)
        XCTAssertEqual(fixture.beams[0].zMM, 3_000, accuracy: 0.1)
        let show = Show(
            name: "Room",
            fixtureTypes: [FixtureType(id: "t", name: "T", modes: [FixtureMode(id: "m", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)])])],
            fixtures: [fixture],
            cues: [],
            playbacks: [],
            scene: StageScene(room: room)
        )
        let mark = PlotMath.marks(show)[0]
        XCTAssertEqual(mark.topX, 2_500, accuracy: 0.1)
        XCTAssertEqual(mark.topY, 4_000, accuracy: 0.1)
        XCTAssertEqual(mark.frontZ, 3_000, accuracy: 0.1)
        XCTAssertEqual(mark.rotation, 90, accuracy: 0.1)
        XCTAssertEqual(mark.pitch, 10, accuracy: 0.1)
        let xml = MVRArchive.xml(show)
        XCTAssertTrue(xml.contains("2500.0000"))
        XCTAssertTrue(xml.contains("4000.0000"))
        XCTAssertTrue(xml.contains("3000.0000"))
        let decoded = try XCTUnwrap(VenueMath.pose(fromMatrix: VenueMath.matrixText(VenueMath.millimeters(fixture, room: room))))
        XCTAssertEqual(decoded.yaw, 90, accuracy: 0.1)
        XCTAssertEqual(decoded.pitch, 10, accuracy: 0.1)
        let archive = ZipArchive.archive([("GeneralSceneDescription.xml", Data(xml.utf8))])
        let imported = try MVRArchive.read(archive)
        XCTAssertEqual(imported.fixtures[0].xMM ?? 0, 2_500, accuracy: 0.1)
        XCTAssertEqual(imported.fixtures[0].yMM ?? 0, 4_000, accuracy: 0.1)
        XCTAssertEqual(imported.fixtures[0].zMM ?? 0, 3_000, accuracy: 0.1)
        XCTAssertEqual(imported.fixtures[0].rotation ?? 0, 90, accuracy: 0.5)
        let legacy = try JSONDecoder().decode(Fixture.self, from: #"{"id":"old","type":"t","mode":"m","universe":1,"address":1,"stageX":0.2}"#.data(using: .utf8)!)
        XCTAssertNil(legacy.xMM)
        XCTAssertTrue(legacy.beams.isEmpty)
        XCTAssertEqual(VenueMath.millimeters(legacy, room: room).xMM, 2_000, accuracy: 0.1)
    }

    func testDerivedBeamPositionsFollowTheFixtureYaw() {
        let room = StageRoom.default
        let fixture = Fixture(id: "bar", typeID: "t", modeID: "m", universe: 1, address: 1, xMM: 1_000, yMM: 2_000, zMM: 5_000)
        let cells = [
            BeamCell(id: "beam-1", column: 0, row: 0, x: 0, y: 0.5),
            BeamCell(id: "beam-2", column: 1, row: 0, x: 1, y: 0.5),
        ]
        let poses = VenueMath.cellPoses(fixture, cells: cells, room: room, symbolWidthMM: 400)
        XCTAssertEqual(poses[0].xMM, 800, accuracy: 0.1)
        XCTAssertEqual(poses[1].xMM, 1_200, accuracy: 0.1)
        XCTAssertEqual(poses[0].zMM, 5_000, accuracy: 0.1)
    }

    func testSweepsRipplesAndMapsUsePositionsNotOrder() {
        let fixtures = [
            Fixture(id: "right", typeID: "mover", modeID: "m", universe: 1, address: 1, xMM: 2_000, yMM: 0, zMM: 0),
            Fixture(id: "left", typeID: "par", modeID: "m", universe: 1, address: 20, xMM: 0, yMM: 0, zMM: 0),
            Fixture(id: "mid", typeID: "par", modeID: "m", universe: 1, address: 21, xMM: 1_000, yMM: 1_000, zMM: 0),
        ]
        let group = Group(id: "mix", fixtureIDs: ["right", "mid", "left"])
        let sweep = CueEffect(id: "sweep", kind: .linearSweep, speedHz: 0, size: 1, groupIDs: ["mix"], width: 0.2)
        let values = EffectSampler.values(sweep, fixtures: fixtures, modes: [:], groups: [group], time: 0)
        XCTAssertEqual(values[FixtureAttribute(fixture: "left", attribute: "dimmer")] ?? 0, 1, accuracy: 0.01)
        XCTAssertEqual(values[FixtureAttribute(fixture: "right", attribute: "dimmer")] ?? 0, 0, accuracy: 0.01)
        let depth = CueEffect(id: "depth", kind: .linearSweep, speedHz: 0, size: 1, angle: 90, width: 0.2)
        let downstage = EffectSampler.values(depth, fixtures: [
            Fixture(id: "back", typeID: "par", modeID: "m", universe: 1, address: 1, xMM: 0, yMM: 0, zMM: 0),
            Fixture(id: "front", typeID: "mover", modeID: "m", universe: 1, address: 10, xMM: 0, yMM: 2_000, zMM: 0),
        ], modes: [:], time: 0)
        XCTAssertEqual(downstage[FixtureAttribute(fixture: "back", attribute: "dimmer")] ?? 0, 1, accuracy: 0.01)
        XCTAssertEqual(downstage[FixtureAttribute(fixture: "front", attribute: "dimmer")] ?? 0, 0, accuracy: 0.01)
        let reverse = CueEffect(id: "backwards", kind: .linearSweep, speedHz: 0, size: 1, direction: -1, width: 0.2)
        let reversed = EffectSampler.values(reverse, fixtures: fixtures, modes: [:], time: 0)
        XCTAssertEqual(reversed[FixtureAttribute(fixture: "right", attribute: "dimmer")] ?? 0, 1, accuracy: 0.01)
        XCTAssertEqual(reversed[FixtureAttribute(fixture: "left", attribute: "dimmer")] ?? 0, 0, accuracy: 0.01)
        let diagonal = SpatialMath.linear([
            SpatialMath.Point(x: 0, y: 0, z: 0),
            SpatialMath.Point(x: 1_000, y: 0, z: 0),
            SpatialMath.Point(x: 1_000, y: 1_000, z: 0),
        ], angleDegrees: 45)
        XCTAssertEqual(diagonal[0], 0, accuracy: 0.001)
        XCTAssertGreaterThan(diagonal[2], diagonal[1])
        let ripple = CueEffect(
            id: "ripple",
            kind: .radialRipple,
            speedHz: 0,
            size: 1,
            width: 0.2,
            originXMM: 0,
            originYMM: 0,
            originZMM: 0
        )
        let wave = EffectSampler.values(ripple, fixtures: fixtures, modes: [:], time: 0)
        XCTAssertEqual(wave[FixtureAttribute(fixture: "left", attribute: "dimmer")] ?? 0, 1, accuracy: 0.01)
        XCTAssertEqual(wave[FixtureAttribute(fixture: "right", attribute: "dimmer")] ?? 0, 0, accuracy: 0.01)
        let later = EffectSampler.values(
            CueEffect(id: "moving", kind: .linearSweep, speedHz: 1, size: 1, width: 0.2),
            fixtures: fixtures,
            modes: [:],
            time: 0.5
        )
        XCTAssertGreaterThan(later[FixtureAttribute(fixture: "mid", attribute: "dimmer")] ?? 0, 0.5)
        let gradient = CueEffect(
            id: "wash",
            kind: .gradientMap,
            speedHz: 0,
            colors: ["ff0000", "0000ff"],
            width: 1
        )
        let colors = EffectSampler.values(gradient, fixtures: fixtures, modes: [:], time: 0)
        XCTAssertGreaterThan(colors[FixtureAttribute(fixture: "left", attribute: "red")] ?? 0, 0.9)
        XCTAssertGreaterThan(colors[FixtureAttribute(fixture: "right", attribute: "blue")] ?? 0, 0.9)
        let image = CueEffect(
            id: "picture",
            kind: .imageMap,
            speedHz: 0,
            colors: ["ff0000", "0000ff", "00ff00", "ffffff"],
            width: 1,
            imageColumns: 2
        )
        let pixels = EffectSampler.values(image, fixtures: fixtures, modes: [:], time: 0)
        XCTAssertGreaterThan(pixels[FixtureAttribute(fixture: "left", attribute: "red")] ?? 0, 0.9)
        XCTAssertGreaterThan(pixels[FixtureAttribute(fixture: "right", attribute: "blue")] ?? 0, 0.9)
    }

    func testCellsSweepFromTheirOwnPositions() {
        let mode = FixtureMode(id: "m", channels: [
            ChannelDef(attribute: "dimmer-1", kind: .intensity),
            ChannelDef(attribute: "dimmer-2", kind: .intensity),
        ], beams: BeamLayout(columns: 2, rows: 1, cells: [
            BeamCell(id: "beam-1", column: 0, row: 0, x: 0, y: 0.5, dimmer: "dimmer-1"),
            BeamCell(id: "beam-2", column: 1, row: 0, x: 1, y: 0.5, dimmer: "dimmer-2"),
        ]))
        let fixture = Fixture(
            id: "bar",
            typeID: "t",
            modeID: "m",
            universe: 1,
            address: 1,
            xMM: 0,
            yMM: 0,
            zMM: 0,
            beams: [
                BeamPose(id: "beam-1", xMM: 0, yMM: 0, zMM: 0),
                BeamPose(id: "beam-2", xMM: 4_000, yMM: 0, zMM: 0),
            ]
        )
        let values = EffectSampler.values(
            CueEffect(id: "cells", kind: .linearSweep, speedHz: 0, size: 1, width: 0.2),
            fixtures: [fixture],
            modes: ["bar": mode],
            time: 0
        )
        XCTAssertEqual(values[FixtureAttribute(fixture: "bar", attribute: "dimmer-1")] ?? 0, 1, accuracy: 0.01)
        XCTAssertEqual(values[FixtureAttribute(fixture: "bar", attribute: "dimmer-2")] ?? 0, 0, accuracy: 0.01)
    }

    func testSpatialEffectsStackUnderAHigherPriorityCue() throws {
        let type = FixtureType(id: "t", name: "T", modes: [
            FixtureMode(id: "m", channels: [
                ChannelDef(attribute: "dimmer", kind: .intensity),
                ChannelDef(attribute: "red", kind: .color),
                ChannelDef(attribute: "green", kind: .color),
                ChannelDef(attribute: "blue", kind: .color),
            ]),
        ])
        let engine = try Engine(show: Show(
            name: "Stack",
            fixtureTypes: [type],
            fixtures: [
                Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1, xMM: 0, yMM: 0, zMM: 0),
                Fixture(id: "b", typeID: "t", modeID: "m", universe: 1, address: 10, xMM: 2_000, yMM: 0, zMM: 0),
            ],
            groups: [Group(id: "all", fixtureIDs: ["b", "a"])],
            cues: [
                Cue(id: "wash", fadeIn: 0, effects: [
                    CueEffect(id: "sweep", kind: .linearSweep, speedHz: 0, size: 1, groupIDs: ["all"], width: 0.2),
                    CueEffect(id: "color", kind: .gradientMap, speedHz: 0, colors: ["ff0000", "0000ff"], groupIDs: ["all"], width: 1),
                ]),
                Cue(id: "hold", fadeIn: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.2)]]),
            ],
            playbacks: [
                Playback(id: "low", priority: 10, cueIDs: ["wash"], moveInBlack: false),
                Playback(id: "high", priority: 40, cueIDs: ["hold"], moveInBlack: false),
            ]
        ))
        engine.time = 0
        try engine.go("low")
        try engine.go("high")
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 0.2, accuracy: 0.02)
        XCTAssertEqual(engine.value(fixture: "b", attribute: "dimmer") ?? -1, 0, accuracy: 0.02)
        XCTAssertGreaterThan(engine.value(fixture: "a", attribute: "red") ?? 0, 0.9)
        XCTAssertGreaterThan(engine.value(fixture: "b", attribute: "blue") ?? 0, 0.9)
    }
}
