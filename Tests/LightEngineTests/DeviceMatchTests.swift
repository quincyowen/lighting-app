import XCTest
@testable import LightEngine

final class DeviceMatchTests: XCTestCase {
    func testNormalized() {
        XCTAssertEqual(DeviceMatch.normalized("APC MINI MIDI 1"), "apc mini")
        XCTAssertEqual(DeviceMatch.normalized("  Launchpad X   Port 2 "), "launchpad x")
        XCTAssertEqual(DeviceMatch.normalized("MIDI 2"), "")
        XCTAssertEqual(DeviceMatch.normalized("nanoKONTROL2"), "nanokontrol2")
    }

    func testMatchOrder() {
        let ports = ["apc mini", "APC MINI MIDI 1", "Launchpad X LPX MIDI In", "nanoKONTROL2 SLIDER/KNOB"]
        XCTAssertEqual(DeviceMatch.match(saved: "APC MINI MIDI 1", ports: ports), "APC MINI MIDI 1")
        XCTAssertEqual(DeviceMatch.match(saved: "APC Mini", ports: ports), "apc mini")
        XCTAssertEqual(DeviceMatch.match(saved: "APC mini 2", ports: ports), "apc mini")
        XCTAssertEqual(DeviceMatch.match(saved: "Launchpad X", ports: ports), "Launchpad X LPX MIDI In")
        XCTAssertEqual(DeviceMatch.match(saved: "nanoKONTROL2", ports: ports), "nanoKONTROL2 SLIDER/KNOB")
    }

    func testNoMatch() {
        XCTAssertNil(DeviceMatch.match(saved: "Push 2", ports: ["APC mini"]))
        XCTAssertNil(DeviceMatch.match(saved: "MIDI 1", ports: ["MIDI 2"]))
        XCTAssertNil(DeviceMatch.match(saved: "X", ports: []))
    }
}
