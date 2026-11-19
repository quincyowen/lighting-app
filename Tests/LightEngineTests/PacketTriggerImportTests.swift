import XCTest
@testable import LightEngine

final class PacketTests: XCTestCase {
    func testArtDmxMatchesArtNet4Layout() {
        var slots = [UInt8](repeating: 0, count: 512)
        slots[0] = 255
        slots[511] = 7
        let packet = ArtNet.encodeDMX(portAddress: 0x0105, sequence: 1, data: slots)
        XCTAssertEqual(packet.count, 18 + 512)
        XCTAssertEqual(Array(packet.prefix(8)), [0x41, 0x72, 0x74, 0x2D, 0x4E, 0x65, 0x74, 0x00])
        XCTAssertEqual(packet[8], 0x00)
        XCTAssertEqual(packet[9], 0x50)
        XCTAssertEqual(packet[10], 0x00)
        XCTAssertEqual(packet[11], 0x0E)
        XCTAssertEqual(packet[12], 1)
        XCTAssertEqual(packet[13], 0)
        XCTAssertEqual(packet[14], 0x05)
        XCTAssertEqual(packet[15], 0x01)
        XCTAssertEqual(packet[16], 0x02)
        XCTAssertEqual(packet[17], 0x00)
        XCTAssertEqual(packet[18], 255)
        XCTAssertEqual(packet[18 + 511], 7)

        let parsed = ArtNet.parseDMX(packet)
        XCTAssertEqual(parsed?.portAddress, 0x0105)
        XCTAssertEqual(parsed?.sequence, 1)
        XCTAssertEqual(parsed?.data.count, 512)
        XCTAssertEqual(parsed?.data[0], 255)
    }

    func testArtPollIsFourteenBytes() {
        let packet = ArtNet.encodePoll()
        XCTAssertEqual(Array(packet), [
            0x41, 0x72, 0x74, 0x2D, 0x4E, 0x65, 0x74, 0x00,
            0x00, 0x20,
            0x00, 0x0E,
            0x02,
            0x00,
        ])
    }

    func testArtPollReplyParse() {
        var packet = Data(count: 239)
        packet.replace(at: 0, ArtNet.id)
        packet[8] = 0x00
        packet[9] = 0x21
        packet[10] = 10
        packet[11] = 0
        packet[12] = 0
        packet[13] = 50
        packet[14] = 0x36
        packet[15] = 0x19
        packet.replace(at: 26, Array("Storm10".utf8) + [0])
        let node = ArtNet.parsePollReply(packet)
        XCTAssertEqual(node?.ip, "10.0.0.50")
        XCTAssertEqual(node?.udpPort, 6454)
        XCTAssertEqual(node?.shortName, "Storm10")
    }

    func testSACNPacketMatchesE131() {
        let cid = [UInt8](repeating: 0xAB, count: 16)
        var slots = [UInt8](repeating: 0, count: 512)
        slots[0] = 200
        slots[10] = 3
        let packet = SACN.encode(
            universe: 300,
            slots: slots,
            sequence: 9,
            priority: 150,
            sourceName: "Test",
            cid: cid
        )
        XCTAssertEqual(packet.count, 638)
        XCTAssertEqual(packet[0], 0x00)
        XCTAssertEqual(packet[1], 0x10)
        XCTAssertEqual(packet[2], 0x00)
        XCTAssertEqual(packet[3], 0x00)
        XCTAssertEqual(Array(packet[4..<16]), [0x41, 0x53, 0x43, 0x2D, 0x45, 0x31, 0x2E, 0x31, 0x37, 0x00, 0x00, 0x00])
        XCTAssertEqual(packet.readBE16(16), 0x726E)
        XCTAssertEqual(packet.readBE32(18), 0x0000_0004)
        XCTAssertEqual(Array(packet[22..<38]), cid)
        XCTAssertEqual(packet.readBE16(38), 0x7258)
        XCTAssertEqual(packet.readBE32(40), 0x0000_0002)
        XCTAssertEqual(packet[44], UInt8(ascii: "T"))
        XCTAssertEqual(packet[48], 0)
        XCTAssertEqual(packet[108], 150)
        XCTAssertEqual(packet[109], 0)
        XCTAssertEqual(packet[110], 0)
        XCTAssertEqual(packet[111], 9)
        XCTAssertEqual(packet[112], 0)
        XCTAssertEqual(packet.readBE16(113), 300)
        XCTAssertEqual(packet.readBE16(115), 0x720B)
        XCTAssertEqual(packet[117], 0x02)
        XCTAssertEqual(packet[118], 0xA1)
        XCTAssertEqual(packet.readBE16(119), 0)
        XCTAssertEqual(packet.readBE16(121), 1)
        XCTAssertEqual(packet.readBE16(123), 513)
        XCTAssertEqual(packet[125], 0)
        XCTAssertEqual(packet[126], 200)
        XCTAssertEqual(packet[136], 3)

        let parsed = SACN.parse(packet)
        XCTAssertEqual(parsed?.universe, 300)
        XCTAssertEqual(parsed?.priority, 150)
        XCTAssertEqual(parsed?.sequence, 9)
        XCTAssertEqual(parsed?.sourceName, "Test")
        XCTAssertEqual(parsed?.startCode, 0)
        XCTAssertEqual(parsed?.slots[0], 200)
        XCTAssertEqual(SACN.multicastAddress(universe: 1), "239.255.0.1")
        XCTAssertEqual(SACN.multicastAddress(universe: 300), "239.255.1.44")
    }

    func testSixteenBitDMXEncoding() throws {
        let engine = try testEngine(
            cues: [Cue(id: "look", fixtureValues: ["mh": ["pan": CueCell(value: 0.5), "dimmer": CueCell(value: 1)]])],
            playbacks: [Playback(id: "main", priority: 1, cueIDs: ["look"], moveInBlack: false)]
        )
        try engine.go("main")
        XCTAssertEqual(engine.dmx(universe: 2, address: 1), 255)
        XCTAssertEqual(engine.dmx(universe: 2, address: 5), 128)
        XCTAssertEqual(engine.dmx(universe: 2, address: 6), 0)
    }
}

final class TriggerAndImportTests: XCTestCase {
    func testMIDILearnAndCueByName() throws {
        let engine = try testEngine(
            cues: [Cue(id: "chorus", name: "song-3/chorus", fixtureValues: ["fw": ["blue": CueCell(value: 1)]])],
            playbacks: [Playback(id: "songs", priority: 10, cueIDs: ["chorus"])]
        )
        engine.learnMIDI(MIDILearn(action: .go, playbackID: "songs"))
        try engine.handleMIDI(channel: 1, note: 42, velocity: 100, noteOn: true)
        XCTAssertEqual(engine.value(fixture: "fw", attribute: "blue"), nil)
        try engine.handleMIDI(channel: 1, note: 42, velocity: 100, noteOn: true)
        near(engine.value(fixture: "fw", attribute: "blue"), 1)

        engine.time = 2
        try engine.goCue(named: "song-3/chorus")
        XCTAssertEqual(engine.stream.latest?.playbacks.first?.cueName, "song-3/chorus")
    }

    func testOSCRoundTripAndFeedback() throws {
        let message = OSCMessage(address: "/light/go", arguments: [.string("song-3/chorus")])
        let decoded = OSC.decode(OSC.encode(message))
        XCTAssertEqual(decoded, [message])

        let fader = OSCMessage(address: "/light/playback/songs/fader", arguments: [.float(0.25)])
        XCTAssertEqual(OSC.decode(OSC.encode(fader)), [fader])

        let engine = try testEngine(
            cues: [Cue(id: "chorus", name: "song-3/chorus", fixtureValues: ["fw": ["dimmer": CueCell(value: 1)]])],
            playbacks: [Playback(id: "songs", priority: 10, cueIDs: ["chorus"], fader: 1)]
        )
        try engine.handleOSC(OSC.encode(message))
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        try engine.handleOSC(OSC.encode(fader))
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.25)

        let feedback = engine.feedbackOSC()
        XCTAssertFalse(feedback.isEmpty)
        let texts = feedback.flatMap(OSC.decode).map(\.address)
        XCTAssertTrue(texts.contains("/light/feedback/playback/songs/active"))
        XCTAssertTrue(texts.contains("/light/feedback/master"))
    }

    func testOpenFixtureLibraryAndLightkeyImport() throws {
        let ofl = """
        {
          "name": "Generic RGB Par",
          "availableChannels": {
            "Dimmer": { "defaultValue": 0, "capability": { "type": "Intensity" } },
            "Red": { "capability": { "type": "ColorIntensity", "color": "Red" } },
            "Pan": { "defaultValue": 128, "fineChannelAliases": ["Pan fine"], "capability": { "type": "Pan" } },
            "Pan fine": { "capability": { "type": "PanFine" } }
          },
          "modes": [
            { "name": "With Pan", "shortName": "pan", "channels": ["Dimmer", "Pan", "Pan fine", null] }
          ]
        }
        """.data(using: .utf8)!
        let type = try FixtureImport.openFixtureLibrary(ofl)
        let mode = try XCTUnwrap(type.modes.first)
        XCTAssertEqual(mode.channels.map(\.attribute), ["dimmer", "pan", ""])
        XCTAssertEqual(mode.channels[1].resolution, .bit16)
        XCTAssertEqual(mode.channels[0].kind, .intensity)
        XCTAssertEqual(mode.channels[1].kind, .position)
        XCTAssertTrue(mode.channels[2].gap)
        XCTAssertEqual(mode.channels[1].defaultValue, 128.0 / 255.0, accuracy: 0.001)

        let table = """
        fixture\tmode\tchannel\tattribute\tkind\tfade\tdefault
        Par\trgb\t1\tdimmer\tintensity\tfade\t0
        Par\trgb\t3\tred\tcolor\tfade\t255
        """.data(using: .utf8)!
        let imported = try FixtureImport.lightkeyTable(table)
        let channels = try XCTUnwrap(imported.modes.first?.channels)
        XCTAssertEqual(channels.count, 3)
        XCTAssertTrue(channels[1].gap)
        XCTAssertEqual(channels[2].attribute, "red")
        XCTAssertEqual(channels[2].defaultValue, 1, accuracy: 0.001)
    }

    func testSampleShowLoadsAndPlaysTheHouseLook() throws {
        let url = packageRoot().appendingPathComponent("Samples/sample-show.json")
        let show = try Show.load(from: url)
        let engine = try Engine(show: show)
        try engine.start()
        near(engine.value(fixture: "fw1", attribute: "dimmer"), 0.5)
        near(engine.value(fixture: "fw1", attribute: "red"), 1)
        near(engine.value(fixture: "fw1", attribute: "green"), 0.8)
        near(engine.value(fixture: "fw1", attribute: "blue"), 0.4)
        near(engine.value(fixture: "house1", attribute: "dimmer"), 0.25)
        near(engine.value(fixture: "mh1", attribute: "dimmer"), 0)
        near(engine.value(fixture: "mh1", attribute: "pan"), 0.5)
        XCTAssertEqual(engine.dmx(universe: 1, address: 1), 128)
        XCTAssertEqual(engine.dmx(universe: 1, address: 3), 204)

        engine.time = 10
        try engine.goCue(named: "song-3/chorus")
        engine.time = 13
        engine.tick()
        near(engine.value(fixture: "fw2", attribute: "dimmer"), 1)
        near(engine.value(fixture: "fw2", attribute: "blue"), 1)
        near(engine.value(fixture: "mh1", attribute: "pan"), 0.5)
        near(engine.value(fixture: "house1", attribute: "dimmer"), 0.25)

        try engine.handleMIDI(channel: 1, note: 60, velocity: 127, noteOn: true)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "overlay" }?.active, true)

        let again = try JSONDecoder().decode(Show.self, from: JSONEncoder().encode(show))
        XCTAssertEqual(again.cues.map(\.id), show.cues.map(\.id))
        XCTAssertEqual(again.playbacks.map(\.priority), [10, 50, 30])
    }

    func testDirectMergerReleaseMath() {
        let dimmer = FixtureAttribute(fixture: "fw", attribute: "dimmer")
        let result = Merger.merge(
            defaults: [dimmer: 0],
            inputs: [
                MergeInput(id: "base", priority: 10, serial: 1, dimmerHTP: false, values: [
                    dimmer: MergeValue(value: 0.4, releaseProgress: 0),
                ]),
                MergeInput(id: "over", priority: 50, serial: 2, dimmerHTP: false, values: [
                    dimmer: MergeValue(value: 1, releaseProgress: 0.5),
                ]),
            ],
            isIntensity: { _ in true }
        )
        XCTAssertEqual(result.values[dimmer] ?? -1, 0.7, accuracy: 0.0001)
        XCTAssertEqual(result.owners[dimmer], "over")
    }
}
