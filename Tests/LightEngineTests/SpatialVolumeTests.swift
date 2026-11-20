import XCTest
@testable import LightEngine

final class SpatialVolumeTests: XCTestCase {
    func testWavesUseHeightAndRipplesCanBeFlatOrRound() {
        let floor = SpatialMath.Point(x: 0, y: 0, z: 0)
        let truss = SpatialMath.Point(x: 0, y: 0, z: 5_000)
        let across = SpatialMath.Point(x: 4_000, y: 0, z: 0)
        let rising = SpatialMath.linear([floor, truss, across], angleDegrees: 0, elevationDegrees: 90)
        XCTAssertEqual(rising[0], 0, accuracy: 0.001)
        XCTAssertEqual(rising[1], 1, accuracy: 0.001)
        XCTAssertEqual(rising[2], 0, accuracy: 0.001)
        let flat = SpatialMath.linear([floor, truss, across], angleDegrees: 0, elevationDegrees: 0)
        XCTAssertEqual(flat[0], 0, accuracy: 0.001)
        XCTAssertEqual(flat[2], 1, accuracy: 0.001)
        XCTAssertEqual(flat[1], 0, accuracy: 0.001)
        let origin = SpatialMath.Point(x: 0, y: 0, z: 0)
        let radial = SpatialMath.radial([floor, truss, across], origin: origin)
        let sphere = SpatialMath.spherical([floor, truss, across], origin: origin)
        XCTAssertEqual(radial[1], 0, accuracy: 0.001)
        XCTAssertEqual(sphere[1], 1, accuracy: 0.001)
        XCTAssertGreaterThan(sphere[1], radial[1])
        let effect = CueEffect(id: "up", kind: .linearSweep, speedHz: 0, size: 1, elevation: 90, width: 0.2)
        let values = EffectSampler.values(effect, fixtures: [
            Fixture(id: "low", typeID: "t", modeID: "m", universe: 1, address: 1, xMM: 0, yMM: 0, zMM: 0),
            Fixture(id: "high", typeID: "t", modeID: "m", universe: 1, address: 2, xMM: 0, yMM: 0, zMM: 5_000),
        ], modes: [:], time: 0)
        XCTAssertEqual(values[FixtureAttribute(fixture: "low", attribute: "dimmer")] ?? 0, 1, accuracy: 0.01)
        XCTAssertEqual(values[FixtureAttribute(fixture: "high", attribute: "dimmer")] ?? 0, 0, accuracy: 0.01)
        let down = CueEffect(id: "down", kind: .linearSweep, speedHz: 0, size: 1, direction: -1, elevation: 90, width: 0.2)
        let reversed = EffectSampler.values(down, fixtures: [
            Fixture(id: "low", typeID: "t", modeID: "m", universe: 1, address: 1, zMM: 0),
            Fixture(id: "high", typeID: "t", modeID: "m", universe: 1, address: 2, zMM: 5_000),
        ], modes: [:], time: 0)
        XCTAssertEqual(reversed[FixtureAttribute(fixture: "high", attribute: "dimmer")] ?? 0, 1, accuracy: 0.01)
        XCTAssertEqual(reversed[FixtureAttribute(fixture: "low", attribute: "dimmer")] ?? 0, 0, accuracy: 0.01)
    }

    func testClockAndSpiralShareAnAxis() {
        let origin = SpatialMath.Point(x: 0, y: 0, z: 0)
        let east = SpatialMath.Point(x: 1_000, y: 0, z: 0)
        let north = SpatialMath.Point(x: 0, y: 1_000, z: 0)
        let farEast = SpatialMath.Point(x: 3_000, y: 0, z: 0)
        let clock = SpatialMath.clock([east, north, farEast], origin: origin, angleDegrees: 0, elevationDegrees: 90)
        XCTAssertEqual(clock[0], clock[2], accuracy: 0.001)
        XCTAssertGreaterThan(abs(clock[0] - clock[1]), 0.05)
        let spiral = SpatialMath.spiral([east, north, farEast], origin: origin, angleDegrees: 0, elevationDegrees: 90)
        XCTAssertGreaterThan(abs(spiral[0] - spiral[2]), 0.05)
        let fixtures = [
            Fixture(id: "east", typeID: "t", modeID: "m", universe: 1, address: 1, xMM: 1_000, yMM: 0, zMM: 0),
            Fixture(id: "north", typeID: "t", modeID: "m", universe: 1, address: 2, xMM: 0, yMM: 1_000, zMM: 0),
        ]
        let effect = CueEffect(
            id: "clock",
            kind: .clockSweep,
            speedHz: 0,
            size: 1,
            elevation: 90,
            width: 1,
            spatialTarget: .position,
            originXMM: 0,
            originYMM: 0,
            originZMM: 0
        )
        let values = EffectSampler.values(effect, fixtures: fixtures, modes: [:], time: 0)
        let eastPan = values[FixtureAttribute(fixture: "east", attribute: "pan")] ?? -1
        let northPan = values[FixtureAttribute(fixture: "north", attribute: "pan")] ?? -1
        XCTAssertGreaterThan(abs(eastPan - northPan), 0.05)
    }

    func testSpatialTargetChoosesColorOrPosition() throws {
        let fixtures = [
            Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1, xMM: 0, yMM: 0, zMM: 0),
            Fixture(id: "b", typeID: "t", modeID: "m", universe: 1, address: 10, xMM: 2_000, yMM: 0, zMM: 0),
        ]
        let color = EffectSampler.values(
            CueEffect(id: "paint", kind: .linearSweep, speedHz: 0, size: 1, colors: ["ff0000", "0000ff"], width: 1, spatialTarget: .color),
            fixtures: fixtures,
            modes: [:],
            time: 0
        )
        XCTAssertGreaterThan(color[FixtureAttribute(fixture: "a", attribute: "red")] ?? 0, 0.9)
        XCTAssertGreaterThan(color[FixtureAttribute(fixture: "b", attribute: "blue")] ?? 0, 0.9)
        let aim = EffectSampler.values(
            CueEffect(id: "aim", kind: .linearSweep, speedHz: 0, size: 1, width: 1, spatialTarget: .position),
            fixtures: fixtures,
            modes: [:],
            time: 0
        )
        let panA = aim[FixtureAttribute(fixture: "a", attribute: "pan")] ?? 0.5
        let panB = aim[FixtureAttribute(fixture: "b", attribute: "pan")] ?? 0.5
        XCTAssertGreaterThan(abs(panA - panB), 0.05)
        XCTAssertNil(aim[FixtureAttribute(fixture: "a", attribute: "dimmer")])
        let legacy = try JSONDecoder().decode(CueEffect.self, from: #"{"id":"old","kind":"linearSweep"}"#.data(using: .utf8)!)
        XCTAssertEqual(legacy.elevation, 0)
        XCTAssertNil(legacy.spatialTarget)
    }

    func testPreviewReachesDMXThatAVisualizerWouldReceive() throws {
        let type = FixtureType(id: "t", name: "T", modes: [
            FixtureMode(id: "m", channels: [
                ChannelDef(attribute: "dimmer", kind: .intensity),
                ChannelDef(attribute: "pan", kind: .position),
                ChannelDef(attribute: "tilt", kind: .position),
            ]),
        ])
        let output = LoopbackOutput()
        let engine = try Engine(show: Show(
            name: "Preview",
            fixtureTypes: [type],
            fixtures: [
                Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1, xMM: 0, yMM: 0, zMM: 0),
                Fixture(id: "b", typeID: "t", modeID: "m", universe: 1, address: 4, xMM: 2_000, yMM: 0, zMM: 4_000),
            ],
            cues: [Cue(id: "idle", fadeIn: 0)],
            playbacks: [Playback(id: "go", priority: 10, cueIDs: ["idle"], moveInBlack: false)]
        ), output: output)
        engine.time = 0
        engine.setSpatialPreview(CueEffect(id: "wave", kind: .linearSweep, speedHz: 1, size: 1, elevation: 45, width: 0.3))
        let first = engine.dmx(universe: 1, address: 1)
        XCTAssertEqual(output.universes[1]?[0], UInt8(first))
        engine.time = 0.45
        engine.tick()
        XCTAssertNotEqual(engine.dmx(universe: 1, address: 1), first)
        XCTAssertEqual(output.universes[1]?[0], UInt8(engine.dmx(universe: 1, address: 1)))
        XCTAssertEqual(engine.controllingPlayback(fixture: "a", attribute: "dimmer"), Engine.previewOwnerID)
    }
}
