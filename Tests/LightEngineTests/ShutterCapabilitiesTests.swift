import XCTest
@testable import LightEngine

final class ShutterCapabilitiesTests: XCTestCase {
    private let caps = [
        CapabilityRange(name: "Blackout", dmxFrom: 0, dmxTo: 7, kind: "other"),
        CapabilityRange(name: "Open", dmxFrom: 8, dmxTo: 15, kind: "open"),
        CapabilityRange(name: "Strobe slow to fast", dmxFrom: 16, dmxTo: 131, kind: "strobe"),
        CapabilityRange(name: "Pulse strobe", dmxFrom: 140, dmxTo: 200, kind: "strobe"),
        CapabilityRange(name: "Open 2", dmxFrom: 255, dmxTo: 250, kind: "open"),
        CapabilityRange(name: "Random", dmxFrom: 201, dmxTo: 249, kind: "effect"),
    ]

    func testStates() {
        XCTAssertEqual(caps.map { ShutterCapabilities.state(of: $0) }, [.closed, .open, .strobe, .pulse, .open, nil])
        XCTAssertEqual(ShutterCapabilities.state(of: CapabilityRange(name: "Shutter", dmxFrom: 0, dmxTo: 3, kind: "Close")), .closed)
    }

    func testRanges() {
        XCTAssertEqual(ShutterCapabilities.ranges(caps), [
            ShutterMap.Range(state: .closed, low: 0, high: 7),
            ShutterMap.Range(state: .open, low: 8, high: 15),
            ShutterMap.Range(state: .strobe, low: 16, high: 131),
            ShutterMap.Range(state: .pulse, low: 140, high: 200),
        ])
        XCTAssertEqual(ShutterCapabilities.ranges([]), [])
    }

    func testDMXOnAMode() throws {
        let mode = FixtureMode(id: "m", name: "M", channels: [
            ChannelDef(attribute: "dimmer", kind: .intensity),
            ChannelDef(attribute: "shutter", kind: .beam, fadeable: false, capabilities: caps),
        ])
        XCTAssertEqual(ShutterCapabilities.dmx(.open, speed: 0.7, in: mode), 8)
        XCTAssertEqual(ShutterCapabilities.dmx(.strobe, speed: 1, in: mode), 131)
        XCTAssertEqual(ShutterCapabilities.dmx(.pulse, speed: 0.5, in: mode), 170)
        XCTAssertNil(ShutterCapabilities.dmx(.open, speed: 0, in: FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)])))
        let strobe = try XCTUnwrap(FixtureTemplates.all.first { $0.id == "strobe" }?.modes.first)
        XCTAssertEqual(ShutterCapabilities.dmx(.strobe, speed: 0, in: strobe), 16)
        XCTAssertNil(ShutterCapabilities.dmx(.pulse, speed: 0, in: strobe))
    }
}
