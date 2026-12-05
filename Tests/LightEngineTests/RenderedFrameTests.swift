import XCTest
@testable import LightEngine

final class RenderedFrameTests: XCTestCase {
    func testRenderedFrameCarriesColorIntensityAndDMX() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "look", name: "Look", fadeIn: 0, fixtureValues: [
                    "fw": ["dimmer": CueCell(value: 1), "red": CueCell(value: 1), "green": CueCell(value: 0), "blue": CueCell(value: 0.25)],
                ]),
            ],
            playbacks: [
                Playback(id: "main", priority: 10, cueIDs: ["look"], moveInBlack: false, activateAtStartup: true),
            ]
        )
        try engine.start()
        let frame = try XCTUnwrap(engine.rendered)
        let fw = try XCTUnwrap(frame.fixtures.first { $0.id == "fw" })
        XCTAssertEqual(fw.dimmer, 1, accuracy: 0.01)
        XCTAssertEqual(fw.red, 1, accuracy: 0.01)
        XCTAssertEqual(fw.green, 0, accuracy: 0.01)
        XCTAssertEqual(fw.blue, 0.25, accuracy: 0.01)
        XCTAssertFalse(fw.mover)
        XCTAssertEqual(fw.beam.dx, 0, accuracy: 0.0001)
        XCTAssertEqual(fw.beam.dy, 0.12, accuracy: 0.0001)
        XCTAssertEqual(fw.stageX, 0.12, accuracy: 0.0001)
        XCTAssertEqual(fw.stageY, 0.18, accuracy: 0.0001)
        let slots = try XCTUnwrap(frame.universes[1])
        XCTAssertEqual(slots.count, 512)
        XCTAssertEqual(slots[0], 255)
        XCTAssertEqual(slots[1], 255)
        XCTAssertEqual(slots[2], 0)
        XCTAssertEqual(Int(slots[3]), Int((0.25 * 255).rounded()))
        XCTAssertEqual(frame.universes[2]?.count, 512)
    }

    func testBlackoutClearsIntensityInTheSnapshot() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "look", fadeIn: 0, fixtureValues: [
                    "fw": ["dimmer": CueCell(value: 1), "red": CueCell(value: 1)],
                ]),
            ],
            playbacks: [
                Playback(id: "main", priority: 10, cueIDs: ["look"], moveInBlack: false, activateAtStartup: true),
            ]
        )
        try engine.start()
        engine.setBlackout(true)
        let frame = try XCTUnwrap(engine.rendered)
        let fw = try XCTUnwrap(frame.fixtures.first { $0.id == "fw" })
        XCTAssertTrue(frame.blackout)
        XCTAssertEqual(fw.dimmer, 0, accuracy: 0.001)
        XCTAssertEqual(frame.universes[1]?[0], 0)
    }

    func testMoverBeamFollowsPanAndTilt() throws {
        var type = genericType()
        type.modes[0].channels.append(ChannelDef(attribute: "tilt", kind: .position, fadeable: true))
        let fixture = Fixture(
            id: "mh",
            name: "Mover",
            typeID: "gen",
            modeID: "std",
            universe: 1,
            address: 1,
            stageX: 0.4,
            stageY: 0.2
        )
        let show = Show(
            name: "Beam",
            fixtureTypes: [type],
            fixtures: [fixture],
            cues: [
                Cue(id: "c", name: "Aim", fadeIn: 0, fixtureValues: [
                    "mh": [
                        "dimmer": CueCell(value: 1),
                        "pan": CueCell(value: 1),
                        "tilt": CueCell(value: 0.25),
                        "red": CueCell(value: 0),
                        "green": CueCell(value: 1),
                        "blue": CueCell(value: 0),
                    ],
                ]),
            ],
            playbacks: [
                Playback(id: "main", priority: 10, cueIDs: ["c"], moveInBlack: false, activateAtStartup: true),
            ]
        )
        let engine = try Engine(show: show)
        try engine.start()
        let frame = try XCTUnwrap(engine.rendered)
        let mh = try XCTUnwrap(frame.fixtures.first)
        XCTAssertTrue(mh.mover)
        XCTAssertEqual(mh.stageX, 0.4, accuracy: 0.0001)
        XCTAssertEqual(mh.stageY, 0.2, accuracy: 0.0001)
        XCTAssertGreaterThan(mh.beam.dx, 0)
        XCTAssertGreaterThan(mh.beam.dy, 0)
        XCTAssertEqual(mh.pan, 1, accuracy: 0.01)
        XCTAssertEqual(mh.tilt, 0.25, accuracy: 0.01)
        let aimed = BeamAim.aim(pan: 0, tilt: 1, mover: true)
        XCTAssertLessThan(aimed.dx, 0)
        XCTAssertGreaterThan(aimed.dy, 0.2)
    }

    func testStagePlacementRoundTripsThroughTheShow() throws {
        var fixture = Fixture(id: "a", name: "A", typeID: "gen", modeID: "std", universe: 1, address: 1)
        let room = StageRoom.default
        let parked = StagePlacement.point(of: fixture, index: 0, count: 1, room: room)
        XCTAssertEqual(parked.x, 0.12, accuracy: 0.0001)
        XCTAssertEqual(parked.y, 0.18, accuracy: 0.0001)

        StagePlacement.place(&fixture, x: 0.25, y: 0.8, room: room)
        XCTAssertEqual(fixture.stageX ?? -1, 0.25, accuracy: 0.0001)
        XCTAssertEqual(fixture.stageY ?? -1, 0.8, accuracy: 0.0001)
        XCTAssertEqual(fixture.xMM ?? -1, 0.25 * room.widthMM, accuracy: 0.01)
        XCTAssertEqual(fixture.yMM ?? -1, 0.8 * room.depthMM, accuracy: 0.01)

        StagePlacement.place(&fixture, x: 4, y: -2, room: room)
        XCTAssertEqual(fixture.stageX ?? -1, 1, accuracy: 0.0001)
        XCTAssertEqual(fixture.stageY ?? -1, 0, accuracy: 0.0001)

        StagePlacement.place(&fixture, x: 0.33, y: 0.66, room: room)
        let show = Show(name: "Plot", fixtureTypes: [genericType()], fixtures: [fixture], cues: [], playbacks: [])
        let data = try JSONEncoder().encode(show)
        let loaded = try JSONDecoder().decode(Show.self, from: data)
        let again = try XCTUnwrap(loaded.fixtures.first)
        let point = StagePlacement.point(of: again, index: 0, count: 1, room: room)
        XCTAssertEqual(point.x, 0.33, accuracy: 0.0001)
        XCTAssertEqual(point.y, 0.66, accuracy: 0.0001)
    }
}

final class SimulatedOutputTests: XCTestCase {
    func testOlderSettingsStayOffSimulation() throws {
        let settings = try JSONDecoder().decode(ShowSettings.self, from: Data("{}".utf8))
        XCTAssertFalse(settings.simulateOutput)
        XCTAssertEqual(DeskOutput.plan(settings), .loopback)
        XCTAssertFalse(DeskOutput.plan(settings).transmits)
    }

    func testMissingTargetBecomesSimulatedOutput() {
        let artnet = ShowSettings(outputProtocol: .artnet, outputHost: " ")
        XCTAssertEqual(DeskOutput.plan(artnet), .simulated("No Art-Net target — simulated output"))
        let sacn = ShowSettings(outputProtocol: .sacn, outputHost: "not-an-ip", sacnMulticast: false)
        XCTAssertEqual(DeskOutput.plan(sacn), .simulated("No sACN target — simulated output"))
        let multicast = ShowSettings(outputProtocol: .sacn, outputHost: "", sacnMulticast: true)
        XCTAssertEqual(multicast.simulateOutput, false)
        if case .sacnMulticast = DeskOutput.plan(multicast) {
        } else {
            XCTFail("multicast should still transmit")
        }
        var forced = ShowSettings(outputProtocol: .artnet, outputHost: "10.0.0.50")
        forced.simulateOutput = true
        XCTAssertEqual(DeskOutput.plan(forced), .simulated("Simulated output — Art-Net and sACN are not sent"))
        let live = ShowSettings(outputProtocol: .artnet, outputHost: "10.0.0.50")
        XCTAssertEqual(DeskOutput.plan(live), .artnet(host: "10.0.0.50", offset: -1))
    }

    func testSimulatedSendKeepsTheFrameAndDoesNotNeedASocket() {
        let output = DeskOutput.open(ShowSettings(outputProtocol: .artnet, outputHost: ""))
        let simulated = output as? SimulatedOutput
        XCTAssertNotNil(simulated)
        output.send(universes: [3: [9, 8, 7]], at: 1.5)
        XCTAssertEqual(simulated?.frames, 1)
        XCTAssertEqual(simulated?.universes[3], [9, 8, 7])
        XCTAssertEqual(simulated?.lastTime ?? 0, 1.5, accuracy: 0.001)
        output.close()
        output.send(universes: [3: [1]], at: 2)
        XCTAssertEqual(simulated?.frames, 2)
    }

    func testGuardedSendReturnsWhileTheNetworkIsSlow() {
        let slow = SlowOutput()
        let output = GuardedOutput(network: slow, note: "slow")
        let started = Date()
        output.send(universes: [1: [4, 5]], at: 0)
        XCTAssertLessThan(Date().timeIntervalSince(started), 0.1)
        XCTAssertEqual(output.capture.universes[1], [4, 5])
        XCTAssertEqual(output.capture.frames, 1)
        output.close()
        XCTAssertEqual(slow.sends, 1)
    }

    func testArtNetSendDoesNotBlockWhenNothingIsListening() throws {
        let output = try ArtNetOutput(host: "192.0.2.1")
        let started = Date()
        for index in 0..<30 {
            var slots = [UInt8](repeating: 0, count: 512)
            slots[0] = UInt8(index)
            output.send(universes: [1: slots], at: Double(index))
        }
        output.close()
        XCTAssertLessThan(Date().timeIntervalSince(started), 2)
        XCTAssertNil(output.lastError)
    }
}

private final class SlowOutput: DMXOutput {
    private(set) var sends = 0

    func send(universes: [Int: [UInt8]], at time: Double) {
        sends += 1
        Thread.sleep(forTimeInterval: 0.25)
    }

    func close() {}
}
